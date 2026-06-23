import 'database_helper.dart';

class UserService {
  static Future<Map<String, dynamic>> getAll() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final results = await db.query('users', orderBy: 'nama ASC');
      return {'success': true, 'data': results};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getById(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      final results = await db.query('users', where: 'id = ?', whereArgs: [id]);
      if (results.isNotEmpty) return {'success': true, 'data': results.first};
      return {'success': false, 'message': 'User tidak ditemukan'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    try {
      final db = await DatabaseHelper.instance.database;
      data['created_at'] = DateTime.now().toIso8601String();
      // default password for created users by admin
      if (!data.containsKey('password') || data['password'].isEmpty) {
        data['password'] = 'password'; 
      }
      await db.insert('users', data);
      return {'success': true, 'message': 'User berhasil dibuat'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update('users', data, where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'User berhasil diupdate'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> delete(int id) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('users', where: 'id = ?', whereArgs: [id]);
      return {'success': true, 'message': 'User berhasil dihapus'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
