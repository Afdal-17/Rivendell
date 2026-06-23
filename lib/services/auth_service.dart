import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/user.dart';
import 'database_helper.dart';
import 'master_db_helper.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String username, String password, String role) async {
    // Check Master Auth
    final account = await MasterDbHelper.instance.getAccountByUsername(username);
    if (account == null || account['password'] != password) {
      return {'success': false, 'message': 'Email atau password salah'};
    }

    final dbName = account['db_name'] as String;
    await DatabaseHelper.instance.initTenantDb(dbName);

    final db = await DatabaseHelper.instance.database;
    final results = await db.query(
      'users', 
      where: 'username = ?', 
      whereArgs: [username]
    );

    if (results.isNotEmpty) {
      final userMap = Map<String, dynamic>.from(results.first);
      
      if (userMap['role'] != role) {
        userMap['role'] = role;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(userMap));
      await prefs.setString('auth_token', 'offline-token-${userMap['id']}');
      await prefs.setString('tenant_db', dbName);
      
      return {
        'success': true,
        'message': 'Login berhasil',
        'data': {
          'user': userMap,
          'token': 'offline-token-${userMap['id']}'
        }
      };
    }

    // Jika user ada di master DB (kredensial benar) tapi tidak ada di tenant DB 
    // (misalnya karena baru saja me-restore file backup dari akun/device lain),
    // maka kita otomatis daftarkan akun ini ke tenant DB yang direstore.
    final newId = await db.insert('users', {
      'nama': account['nama'],
      'username': account['username'],
      'password': account['password'],
      'role': role,
      'created_at': DateTime.now().toIso8601String(),
    });

    final newUserMap = {
      'id': newId,
      'nama': account['nama'],
      'username': account['username'],
      'role': role,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(newUserMap));
    await prefs.setString('auth_token', 'offline-token-$newId');
    await prefs.setString('tenant_db', dbName);

    return {
      'success': true,
      'message': 'Login berhasil (Data dipulihkan)',
      'data': {
        'user': newUserMap,
        'token': 'offline-token-$newId'
      }
    };
  }

  static Future<Map<String, dynamic>> register(
      String nama, String username, String password, String passwordConfirmation) async {
    if (password != passwordConfirmation) {
      return {'success': false, 'message': 'Password tidak cocok'};
    }

    final existingAccount = await MasterDbHelper.instance.getAccountByUsername(username);
    if (existingAccount != null) {
      return {'success': false, 'message': 'Username sudah terdaftar'};
    }

    final dbName = 'pos_tenant_${DateTime.now().millisecondsSinceEpoch}.db';
    
    await MasterDbHelper.instance.insertAccount({
      'nama': nama,
      'username': username,
      'password': password,
      'db_name': dbName,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Initialize the new tenant database
    await DatabaseHelper.instance.initTenantDb(dbName);
    final db = await DatabaseHelper.instance.database;
    
    // Check if user already exists in tenant DB (shouldn't happen since DB is fresh)
    final id = await db.insert('users', {
      'nama': nama,
      'username': username,
      'password': password,
      'role': 'admin', // First user registered for a tenant should be admin
      'created_at': DateTime.now().toIso8601String()
    });

    final newUser = await db.query('users', where: 'id = ?', whereArgs: [id]);
    final userMap = newUser.first;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(userMap));
    await prefs.setString('auth_token', 'offline-token-$id');
    await prefs.setString('tenant_db', dbName);

    return {
      'success': true,
      'message': 'Registrasi berhasil',
      'data': {
        'user': userMap,
        'token': 'offline-token-$id'
      }
    };
  }

  static Future<void> logout() async {
    await logoutLocally();
  }

  static Future<void> logoutLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('auth_token');
    await prefs.remove('tenant_db');
    await DatabaseHelper.instance.closeDb();
  }

  static Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('user_data');
    if (data != null) return User.fromJson(jsonDecode(data));
    return null;
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') != null;
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final dbName = prefs.getString('tenant_db');
    if (dbName != null) {
      await DatabaseHelper.instance.initTenantDb(dbName);
    }
    
    final user = await getSavedUser();
    if (user != null) {
      final db = await DatabaseHelper.instance.database;
      final results = await db.query('users', where: 'id = ?', whereArgs: [user.id]);
      if (results.isNotEmpty) {
        return {'success': true, 'data': results.first};
      }
    }
    return {'success': false, 'message': 'User tidak ditemukan'};
  }

  static Future<Map<String, dynamic>> updateProfile({
    XFile? foto,
    String? nama,
    String? username,
  }) async {
    try {
      final user = await getSavedUser();
      if (user == null) return {'success': false, 'message': 'User tidak ditemukan'};

      final db = await DatabaseHelper.instance.database;
      Map<String, dynamic> updateData = {};
      
      if (nama != null && nama.isNotEmpty) updateData['nama'] = nama;
      if (username != null && username.isNotEmpty) updateData['username'] = username;

      if (foto != null) {
        // Save image to local documents directory
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(foto.path)}';
        final savedImage = File(p.join(appDir.path, fileName));
        await File(foto.path).copy(savedImage.path);
        
        updateData['foto_profil'] = savedImage.path;
        updateData['foto_profil_url'] = savedImage.path;
      }

      await db.update('users', updateData, where: 'id = ?', whereArgs: [user.id]);

      // Get updated user data
      final results = await db.query('users', where: 'id = ?', whereArgs: [user.id]);
      final updatedUser = results.first;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(updatedUser));

      // Update master DB as well (only fields that exist in accounts table)
      final masterUpdate = <String, dynamic>{};
      if (updateData.containsKey('nama')) masterUpdate['nama'] = updateData['nama'];
      if (updateData.containsKey('username')) masterUpdate['username'] = updateData['username'];
      if (updateData.containsKey('password')) masterUpdate['password'] = updateData['password'];
      if (masterUpdate.isNotEmpty) {
        await MasterDbHelper.instance.updateAccount(user.username, masterUpdate);
      }

      return {
        'success': true,
        'message': 'Profil berhasil diupdate',
        'data': updatedUser
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> switchRole() async {
    try {
      final user = await getSavedUser();
      if (user == null) return {'success': false, 'message': 'Belum login'};

      final db = await DatabaseHelper.instance.database;
      final newRole = user.role == 'admin' ? 'kasir' : 'admin';
      
      await db.update('users', {'role': newRole}, where: 'id = ?', whereArgs: [user.id]);
      
      final results = await db.query('users', where: 'id = ?', whereArgs: [user.id]);
      final updatedUser = results.first;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(updatedUser));

      return {
        'success': true,
        'message': 'Role berhasil diubah',
        'data': updatedUser
      };
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
