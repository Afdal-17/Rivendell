import '../models/penjualan.dart';
import '../models/pembelian.dart';
import '../models/kustomer.dart';
import '../models/pemasok.dart';
import '../models/pengeluaran.dart';
import 'package:flutter/foundation.dart';
import 'database_helper.dart';

class TransaksiService {
  // ── Penjualan ──
  static Future<Map<String, dynamic>> createPenjualan({
    required int userId,
    int? kustomerId,
    required double diskon,
    required String metodePembayaran,
    required double jumlahPembayaran,
    required String tanggalPenjualan,
    required List<Map<String, dynamic>> barang,
  }) async {
    debugPrint('🛒 createPenjualan: Menyimpan ke SQLite lokal');
    try {
      final idLocal = await DatabaseHelper.instance.createPenjualan(
        {
          'user_id': userId,
          'kustomer_id': kustomerId,
          'diskon': diskon,
          'metode_pembayaran': metodePembayaran,
          'jumlah_pembayaran': jumlahPembayaran,
          'tanggal_penjualan': tanggalPenjualan,
        },
        barang,
      );

      return {
        'success': true,
        'message': 'Transaksi berhasil disimpan',
        'data': {'id_faktur': 'OFFLINE-$idLocal'},
        'offline': true,
      };
    } catch (e) {
      debugPrint('❌ SQLite createPenjualan error: $e');
      return {
        'success': false,
        'message': 'Gagal menyimpan transaksi: $e',
      };
    }
  }

  static Future<List<Penjualan>> getPenjualanList({String? status, String? tanggalDari, String? tanggalSampai}) async {
    try {
      final localData = await DatabaseHelper.instance.getPenjualanList(
        status: status,
        tanggalDari: tanggalDari,
        tanggalSampai: tanggalSampai,
      );
      return localData.map((e) => Penjualan.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Penjualan?> getPenjualanDetail(int id) async {
    // Actually our id is id_local (String), but UI passes int? We might need to handle this in UI, 
    // but for now return null as we don't have detail API anymore, list provides everything.
    return null; 
  }

  // ── Pembelian ──
  static Future<List<Pembelian>> getPembelianList({String? status}) async {
    try {
      final localData = await DatabaseHelper.instance.getPembelianList(status: status);
      return localData.map((e) => Pembelian.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createPembelian(Map<String, dynamic> body) async {
    try {
      List<Map<String, dynamic>> items = List<Map<String, dynamic>>.from(body['barang'] ?? []);
      Map<String, dynamic> p = Map.from(body);
      p.remove('barang');
      p['created_at'] = DateTime.now().toIso8601String();
      
      await DatabaseHelper.instance.insertPembelian(p, items);
      return {'success': true, 'message': 'Pembelian berhasil disimpan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updatePembelianStatus(int id, String status) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update('pembelian', {'status': status}, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Status diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Kustomer ──
  static Future<List<Kustomer>> getKustomerList({String? search}) async {
    try {
      final localData = await DatabaseHelper.instance.getKustomerList(search: search);
      return localData.map((e) => Kustomer.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createKustomer(Map<String, dynamic> body) async {
    try {
      body['created_at'] = DateTime.now().toIso8601String();
      await DatabaseHelper.instance.insertKustomer(body);
      return {'success': true, 'message': 'Kustomer ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateKustomer(int id, Map<String, dynamic> body) async {
    try {
      await DatabaseHelper.instance.updateKustomer(id, body);
      return {'success': true, 'message': 'Kustomer diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteKustomer(int id) async {
    try {
      await DatabaseHelper.instance.deleteKustomer(id);
      return {'success': true, 'message': 'Kustomer dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Pemasok ──
  static Future<List<Pemasok>> getPemasokList() async {
    try {
      final localData = await DatabaseHelper.instance.getPemasokList();
      return localData.map((e) => Pemasok.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createPemasok(Map<String, dynamic> body) async {
    try {
      body['created_at'] = DateTime.now().toIso8601String();
      await DatabaseHelper.instance.insertPemasok(body);
      return {'success': true, 'message': 'Pemasok ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updatePemasok(int id, Map<String, dynamic> body) async {
    try {
      await DatabaseHelper.instance.updatePemasok(id, body);
      return {'success': true, 'message': 'Pemasok diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deletePemasok(int id) async {
    try {
      await DatabaseHelper.instance.deletePemasok(id);
      return {'success': true, 'message': 'Pemasok dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Pengeluaran ──
  static Future<List<Pengeluaran>> getPengeluaranList({String? tanggalDari, String? tanggalSampai}) async {
    try {
      final localData = await DatabaseHelper.instance.getPengeluaranList(tanggalDari: tanggalDari, tanggalSampai: tanggalSampai);
      return localData.map((e) => Pengeluaran.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createPengeluaran(Map<String, dynamic> body) async {
    try {
      body['created_at'] = DateTime.now().toIso8601String();
      await DatabaseHelper.instance.insertPengeluaran(body);
      return {'success': true, 'message': 'Pengeluaran ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
