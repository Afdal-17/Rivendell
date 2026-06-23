import 'database_helper.dart';

class ShiftKasirService {
  static Future<Map<String, dynamic>> getShiftAktif(int userId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final results = await db.query(
        'shift_kasir', 
        where: 'user_id = ? AND status = ?', 
        whereArgs: [userId, 'buka'],
        orderBy: 'id DESC',
        limit: 1
      );
      
      if (results.isNotEmpty) {
        return {'success': true, 'data': results.first};
      }
      return {'success': false, 'message': 'Tidak ada shift aktif'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> bukaShift(int userId, double kasAwal) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final data = {
        'user_id': userId,
        'kas_awal': kasAwal,
        'waktu_buka': DateTime.now().toIso8601String(),
        'status': 'buka',
        'created_at': DateTime.now().toIso8601String()
      };
      
      final id = await db.insert('shift_kasir', data);
      final results = await db.query('shift_kasir', where: 'id = ?', whereArgs: [id]);
      
      return {'success': true, 'message': 'Shift berhasil dibuka', 'data': results.first};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> tutupShift(int userId, double kasAkhir, {String? catatan}) async {
    try {
      final db = await DatabaseHelper.instance.database;
      
      // Get aktif shift
      final aktifShift = await getShiftAktif(userId);
      if (aktifShift['success'] != true || aktifShift['data'] == null) {
        return {'success': false, 'message': 'Tidak ada shift aktif untuk ditutup'};
      }

      final id = aktifShift['data']['id'];
      
      final data = {
        'kas_akhir': kasAkhir,
        'waktu_tutup': DateTime.now().toIso8601String(),
        'status': 'tutup',
      };
      if (catatan != null) data['catatan'] = catatan;
      
      await db.update('shift_kasir', data, where: 'id = ?', whereArgs: [id]);
      
      final results = await db.query('shift_kasir', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'Shift berhasil ditutup', 'data': results.first};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getRiwayatShift() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final results = await db.query('shift_kasir', orderBy: 'id DESC');
      return {'success': true, 'data': results};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
