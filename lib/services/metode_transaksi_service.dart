import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/metode_transaksi.dart';
import 'database_helper.dart';

class MetodeTransaksiService {
  static Future<List<MetodeTransaksi>> getAll() async {
    try {
      final localData = await DatabaseHelper.instance.getMetodeTransaksiList();
      return localData.map((e) => MetodeTransaksi.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> create({
    required String nama,
    required String kode,
    String? deskripsi,
    bool isAktif = true,
    XFile? gambar,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;
      String? localImagePath;
      if (gambar != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(gambar.path)}';
        localImagePath = p.join(appDir.path, fileName);
        await File(gambar.path).copy(localImagePath);
      }
      
      final data = {
        'nama': nama,
        'kode': kode,
        'deskripsi': deskripsi,
        'is_aktif': isAktif ? 1 : 0,
        'gambar_qris': localImagePath,
        'created_at': DateTime.now().toIso8601String()
      };
      
      await db.insert('metode_transaksi', data);
      return {'success': true, 'message': 'Metode Transaksi berhasil ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> update({
    required int id,
    String? nama,
    String? kode,
    String? deskripsi,
    bool? isAktif,
    XFile? gambar,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;
      Map<String, dynamic> data = {};
      
      if (nama != null) data['nama'] = nama;
      if (kode != null) data['kode'] = kode;
      if (deskripsi != null) data['deskripsi'] = deskripsi;
      if (isAktif != null) data['is_aktif'] = isAktif ? 1 : 0;

      if (gambar != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(gambar.path)}';
        final localImagePath = p.join(appDir.path, fileName);
        await File(gambar.path).copy(localImagePath);
        data['gambar_qris'] = localImagePath;
      }
      
      await db.update('metode_transaksi', data, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Metode Transaksi berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> delete(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('metode_transaksi', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Metode Transaksi dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
