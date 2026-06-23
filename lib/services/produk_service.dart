import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/produk.dart';
import '../models/kategori.dart';
import '../models/brand.dart';
import '../models/ukuran_produk.dart';
import 'database_helper.dart';

class ProdukService {
  // ── Produk ──
  static Future<List<Produk>> getProdukList({String? search, int? kategoriId, int? brandId}) async {
    try {
      final localData = await DatabaseHelper.instance.getProdukList(search: search, kategoriId: kategoriId, brandId: brandId);
      return localData.map((e) => Produk.fromJson(e)).toList();
    } catch (e) {
      debugPrint('❌ SQLite getProdukList error: $e');
      return [];
    }
  }

  static Future<Produk?> getProdukDetail(int id) async {
    final db = await DatabaseHelper.instance.database;
    final results = await db.query('produk', where: 'id = ?', whereArgs: [id]);
    if (results.isNotEmpty) {
      return Produk.fromJson(results.first);
    }
    return null;
  }

  static Future<Map<String, dynamic>> createProduk(Map<String, String> fields, {String? imagePath}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      String? localImagePath;
      if (imagePath != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagePath)}';
        localImagePath = p.join(appDir.path, fileName);
        await File(imagePath).copy(localImagePath);
      }
      
      final data = {
        'nama': fields['nama'],
        'kode': fields['kode'],
        'kategori_id': int.tryParse(fields['kategori_id'] ?? '0') ?? 0,
        'brand_id': int.tryParse(fields['brand_id'] ?? '0') ?? 0,
        'deskripsi': fields['deskripsi'],
        'gambar': localImagePath,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      await db.insert('produk', data);
      return {'success': true, 'message': 'Produk berhasil ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProduk(int id, Map<String, String> fields, {String? imagePath}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      Map<String, dynamic> data = {};
      
      if (fields.containsKey('nama')) data['nama'] = fields['nama'];
      if (fields.containsKey('kode')) data['kode'] = fields['kode'];
      if (fields.containsKey('kategori_id')) data['kategori_id'] = int.tryParse(fields['kategori_id']!);
      if (fields.containsKey('brand_id')) data['brand_id'] = int.tryParse(fields['brand_id']!);
      if (fields.containsKey('deskripsi')) data['deskripsi'] = fields['deskripsi'];

      if (imagePath != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagePath)}';
        final localImagePath = p.join(appDir.path, fileName);
        await File(imagePath).copy(localImagePath);
        data['gambar'] = localImagePath;
      }
      
      await db.update('produk', data, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Produk berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduk(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('produk', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Produk dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Kategori ──
  static Future<List<Kategori>> getKategoriList() async {
    try {
      final localData = await DatabaseHelper.instance.getKategoriList();
      return localData.map((e) => Kategori.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createKategori(String nama, String? deskripsi) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final now = DateTime.now().toIso8601String();
      await db.insert('kategori', {'nama': nama, 'deskripsi': deskripsi, 'created_at': now, 'updated_at': now});
      return {'success': true, 'message': 'Kategori berhasil ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateKategori(int id, String nama, String? deskripsi) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update('kategori', {'nama': nama, 'deskripsi': deskripsi}, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Kategori diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteKategori(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('kategori', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Kategori dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Brand ──
  static Future<List<Brand>> getBrandList() async {
    try {
      final localData = await DatabaseHelper.instance.getBrandList();
      return localData.map((e) => Brand.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createBrand(String nama) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final now = DateTime.now().toIso8601String();
      await db.insert('brand', {'nama': nama, 'created_at': now, 'updated_at': now});
      return {'success': true, 'message': 'Brand berhasil ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateBrand(int id, String nama) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update('brand', {'nama': nama}, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Brand diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteBrand(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('brand', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Brand dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Ukuran Produk ──
  static Future<List<UkuranProduk>> getUkuranProdukList({int? produkId, bool? stokMenipis, String? search}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      String query = 'SELECT * FROM ukuran_produk WHERE 1=1';
      List<dynamic> args = [];

      if (produkId != null) {
        query += ' AND produk_id = ?';
        args.add(produkId);
      }
      if (stokMenipis == true) {
        query += ' AND stok <= stok_minimum';
      }
      if (search != null && search.isNotEmpty) {
        query += ' AND (sku LIKE ? OR ukuran LIKE ? OR warna LIKE ?)';
        args.addAll(['%$search%', '%$search%', '%$search%']);
      }

      final results = await db.rawQuery(query, args);
      return results.map((e) => UkuranProduk.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createUkuranProduk(Map<String, dynamic> data) async {
    try {
      final db = await DatabaseHelper.instance.database;
      data['created_at'] = DateTime.now().toIso8601String();
      data['updated_at'] = DateTime.now().toIso8601String();
      await db.insert('ukuran_produk', data);
      return {'success': true, 'message': 'Ukuran berhasil ditambahkan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateUkuranProduk(int id, Map<String, dynamic> data) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update('ukuran_produk', data, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Ukuran diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteUkuranProduk(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('ukuran_produk', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Ukuran dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
