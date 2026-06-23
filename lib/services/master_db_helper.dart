import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class MasterDbHelper {
  static final MasterDbHelper instance = MasterDbHelper._init();
  static Database? _database;

  MasterDbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('master_auth.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    debugPrint('📦 Master DB path: $path');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS accounts');
    await _createDB(db, newVersion);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        db_name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertAccount(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('accounts', data);
  }

  Future<Map<String, dynamic>?> getAccountByUsername(String username) async {
    final db = await database;
    final res = await db.query('accounts', where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<void> updateAccount(String username, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('accounts', data, where: 'username = ?', whereArgs: [username]);
  }
}
