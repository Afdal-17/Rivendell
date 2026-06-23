import 'database_helper.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class LaporanService {
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

      // Hari ini - use jumlah_total (the actual sale amount) and total_laba
      final resHariIni = await db.rawQuery('''
        SELECT 
          COUNT(id) as jumlah_transaksi,
          COALESCE(SUM(jumlah_total), 0) as total_penjualan,
          COALESCE(SUM(total_laba), 0) as total_laba
        FROM penjualan
        WHERE tanggal_penjualan LIKE ? AND status = 'selesai'
      ''', ['$today%']);

      // Bulan ini
      final resBulanIni = await db.rawQuery('''
        SELECT 
          COUNT(id) as jumlah_transaksi,
          COALESCE(SUM(jumlah_total), 0) as total_penjualan,
          COALESCE(SUM(total_laba), 0) as total_laba
        FROM penjualan
        WHERE tanggal_penjualan LIKE ? AND status = 'selesai'
      ''', ['$currentMonth%']);

      // Stok menipis - return flat fields for dashboard consumption
      final stokMenipis = await db.rawQuery('''
        SELECT up.*, p.nama AS produk_nama, p.gambar AS produk_gambar
        FROM ukuran_produk up
        JOIN produk p ON p.id = up.produk_id
        WHERE up.stok <= up.stok_minimum
        ORDER BY up.stok ASC
        LIMIT 10
      ''');

      Map<String, dynamic> data = {
        'hari_ini': {
          'total_penjualan': resHariIni.first['total_penjualan'] ?? 0,
          'total_laba': resHariIni.first['total_laba'] ?? 0,
          'jumlah_transaksi': resHariIni.first['jumlah_transaksi'] ?? 0,
        },
        'bulan_ini': {
          'total_penjualan': resBulanIni.first['total_penjualan'] ?? 0,
          'total_laba': resBulanIni.first['total_laba'] ?? 0,
          'jumlah_transaksi': resBulanIni.first['jumlah_transaksi'] ?? 0,
        },
        'stok_menipis': stokMenipis,
      };

      return {'success': true, 'data': data};
    } catch (e) {
      debugPrint('❌ getDashboard error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getHarian({String? tanggal}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final targetDate = tanggal ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Main sales summary
      final res = await db.rawQuery('''
        SELECT 
          COUNT(id) as jumlah_transaksi,
          COALESCE(SUM(jumlah_total), 0) as total_penjualan,
          COALESCE(SUM(total_modal), 0) as total_modal,
          COALESCE(SUM(total_laba), 0) as total_laba_kotor
        FROM penjualan
        WHERE tanggal_penjualan LIKE ? AND status = 'selesai'
      ''', ['$targetDate%']);

      // Pengeluaran for the day
      final pengeluaranRes = await db.rawQuery('''
        SELECT COALESCE(SUM(jumlah), 0) as total_pengeluaran
        FROM pengeluaran
        WHERE tanggal_pengeluaran LIKE ?
      ''', ['$targetDate%']);

      final totalLabaKotor = _toDouble(res.first['total_laba_kotor']);
      final totalPengeluaran = _toDouble(pengeluaranRes.first['total_pengeluaran']);

      return {
        'success': true, 
        'data': {
          'total_penjualan': res.first['total_penjualan'] ?? 0,
          'total_modal': res.first['total_modal'] ?? 0,
          'total_laba_kotor': totalLabaKotor,
          'total_pengeluaran': totalPengeluaran,
          'laba_bersih': totalLabaKotor - totalPengeluaran,
          'jumlah_transaksi': res.first['jumlah_transaksi'] ?? 0,
        }
      };
    } catch (e) {
      debugPrint('❌ getHarian error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getBulanan({int? bulan, int? tahun}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final t = tahun ?? DateTime.now().year;
      final b = bulan ?? DateTime.now().month;
      final monthStr = b.toString().padLeft(2, '0');
      final targetMonth = '$t-$monthStr';

      // Main sales summary
      final res = await db.rawQuery('''
        SELECT 
          COUNT(id) as jumlah_transaksi,
          COALESCE(SUM(jumlah_total), 0) as total_penjualan,
          COALESCE(SUM(total_modal), 0) as total_modal,
          COALESCE(SUM(total_laba), 0) as total_laba_kotor
        FROM penjualan
        WHERE tanggal_penjualan LIKE ? AND status = 'selesai'
      ''', ['$targetMonth%']);

      // Pengeluaran
      final pengeluaranRes = await db.rawQuery('''
        SELECT COALESCE(SUM(jumlah), 0) as total_pengeluaran
        FROM pengeluaran
        WHERE tanggal_pengeluaran LIKE ?
      ''', ['$targetMonth%']);

      // Pembelian
      final pembelianRes = await db.rawQuery('''
        SELECT COALESCE(SUM(total_bayar), 0) as total_pembelian
        FROM pembelian
        WHERE tanggal_pembelian LIKE ?
      ''', ['$targetMonth%']);

      // Daily breakdown
      final dailySales = await db.rawQuery('''
        SELECT 
          substr(tanggal_penjualan, 1, 10) as tanggal, 
          COALESCE(SUM(jumlah_total), 0) as total,
          COUNT(id) as transaksi
        FROM penjualan
        WHERE tanggal_penjualan LIKE ? AND status = 'selesai'
        GROUP BY substr(tanggal_penjualan, 1, 10)
        ORDER BY tanggal ASC
      ''', ['$targetMonth%']);

      final totalLabaKotor = _toDouble(res.first['total_laba_kotor']);
      final totalPengeluaran = _toDouble(pengeluaranRes.first['total_pengeluaran']);

      return {
        'success': true, 
        'data': {
          'total_penjualan': res.first['total_penjualan'] ?? 0,
          'total_modal': res.first['total_modal'] ?? 0,
          'total_laba_kotor': totalLabaKotor,
          'total_pengeluaran': totalPengeluaran,
          'total_pembelian': pembelianRes.first['total_pembelian'] ?? 0,
          'laba_bersih': totalLabaKotor - totalPengeluaran,
          'jumlah_transaksi': res.first['jumlah_transaksi'] ?? 0,
          'per_hari': dailySales,
        }
      };
    } catch (e) {
      debugPrint('❌ getBulanan error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getLaba({String? tanggalDari, String? tanggalSampai}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      String whereClause = "status = 'selesai'";
      List<String> args = [];
      if (tanggalDari != null) {
        whereClause += ' AND substr(tanggal_penjualan, 1, 10) >= ?';
        args.add(tanggalDari);
      }
      if (tanggalSampai != null) {
        whereClause += ' AND substr(tanggal_penjualan, 1, 10) <= ?';
        args.add(tanggalSampai);
      }

      final res = await db.rawQuery('''
        SELECT 
          COALESCE(SUM(jumlah_total), 0) as total_pendapatan,
          COALESCE(SUM(total_modal), 0) as total_hpp,
          COALESCE(SUM(total_laba), 0) as total_laba
        FROM penjualan
        WHERE $whereClause
      ''', args);

      return {
        'success': true, 
        'data': {
          'total_pendapatan': res.first['total_pendapatan'] ?? 0,
          'total_hpp': res.first['total_hpp'] ?? 0,
          'total_laba': res.first['total_laba'] ?? 0,
        }
      };
    } catch (e) {
      debugPrint('❌ getLaba error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static double _toDouble(dynamic v) => double.tryParse(v?.toString() ?? '0') ?? 0;
}
