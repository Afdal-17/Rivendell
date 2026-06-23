import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Production-ready DatabaseHelper for Rivendell POS (Full Offline SQLite)
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static String _dbName = 'pos.db';

  DatabaseHelper._init();

  Future<void> initTenantDb(String dbName) async {
    if (_database != null && _dbName == dbName) return;
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    _dbName = dbName;
    _database = await _initDB(_dbName);
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_dbName);
    return _database!;
  }

  Future<void> closeDb() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    debugPrint('📦 Database path: $path');
    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onOpen: (db) => debugPrint('✅ Database opened: pos.db'),
    );
  }

  // ─────────────────────────────────────────────
  // UPGRADE (drop all & recreate for dev)
  // ─────────────────────────────────────────────
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    debugPrint('⬆️ Upgrading DB from v$oldVersion to v$newVersion');
    final tables = [
      'session', 'laporan_laba', 'shift_kasir', 'pengeluaran',
      'pergerakan_stok', 'barang_retur_penjualan', 'retur_penjualan',
      'barang_penjualan', 'penjualan', 'kustomer', 'barang_pembelian',
      'pembelian', 'pemasok', 'ukuran_produk', 'produk', 'brand',
      'kategori', 'metode_transaksi', 'users',
    ];
    for (final t in tables) {
      await db.execute('DROP TABLE IF EXISTS $t');
    }
    await _createDB(db, newVersion);
  }

  // ─────────────────────────────────────────────
  // CREATE ALL TABLES
  // ─────────────────────────────────────────────
  Future<void> _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    // 1. USERS
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        nama          TEXT    NOT NULL,
        username      TEXT    NOT NULL UNIQUE,
        password      TEXT    NOT NULL,
        role          TEXT    NOT NULL DEFAULT 'kasir',
        foto_profil   TEXT,
        foto_profil_url TEXT,
        is_aktif      INTEGER NOT NULL DEFAULT 1,
        created_at    TEXT    NOT NULL,
        updated_at    TEXT
      )
    ''');

    // 2. KATEGORI
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kategori (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        nama       TEXT    NOT NULL,
        deskripsi  TEXT,
        created_at TEXT    NOT NULL,
        updated_at TEXT
      )
    ''');

    // 3. BRAND
    await db.execute('''
      CREATE TABLE IF NOT EXISTS brand (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        nama       TEXT    NOT NULL,
        deskripsi  TEXT,
        created_at TEXT    NOT NULL,
        updated_at TEXT
      )
    ''');

    // 4. PRODUK
    await db.execute('''
      CREATE TABLE IF NOT EXISTS produk (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori_id INTEGER NOT NULL,
        brand_id    INTEGER,
        nama        TEXT    NOT NULL,
        kode        TEXT    NOT NULL UNIQUE,
        deskripsi   TEXT,
        gambar      TEXT,
        is_aktif    INTEGER NOT NULL DEFAULT 1,
        created_at  TEXT    NOT NULL,
        updated_at  TEXT,
        FOREIGN KEY (kategori_id) REFERENCES kategori(id),
        FOREIGN KEY (brand_id)    REFERENCES brand(id)
      )
    ''');

    // 5. UKURAN PRODUK (varian stok per ukuran/warna)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ukuran_produk (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        produk_id         INTEGER NOT NULL,
        ukuran            TEXT    NOT NULL,
        warna             TEXT,
        sku               TEXT,
        barkode           TEXT,
        harga_pembelian   REAL    NOT NULL DEFAULT 0,
        harga_penjualan   REAL    NOT NULL DEFAULT 0,
        stok              INTEGER NOT NULL DEFAULT 0,
        stok_minimum      INTEGER NOT NULL DEFAULT 5,
        created_at        TEXT    NOT NULL,
        updated_at        TEXT,
        FOREIGN KEY (produk_id) REFERENCES produk(id) ON DELETE CASCADE
      )
    ''');

    // 6. PEMASOK
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pemasok (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        nama       TEXT    NOT NULL,
        telepon    TEXT,
        email      TEXT,
        alamat     TEXT,
        keterangan TEXT,
        created_at TEXT    NOT NULL,
        updated_at TEXT
      )
    ''');

    // 7. PEMBELIAN (stok masuk dari pemasok)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pembelian (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        no_pembelian        TEXT    NOT NULL UNIQUE,
        pemasok_id          INTEGER,
        user_id             INTEGER NOT NULL,
        total_harga         REAL    NOT NULL DEFAULT 0,
        diskon              REAL    NOT NULL DEFAULT 0,
        total_bayar         REAL    NOT NULL DEFAULT 0,
        status              TEXT    NOT NULL DEFAULT 'selesai',
        catatan             TEXT,
        tanggal_pembelian   TEXT    NOT NULL,
        created_at          TEXT    NOT NULL,
        updated_at          TEXT,
        FOREIGN KEY (pemasok_id) REFERENCES pemasok(id),
        FOREIGN KEY (user_id)    REFERENCES users(id)
      )
    ''');

    // 8. BARANG PEMBELIAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS barang_pembelian (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        pembelian_id    INTEGER NOT NULL,
        ukuran_produk_id INTEGER NOT NULL,
        qty             INTEGER NOT NULL DEFAULT 1,
        harga_beli      REAL    NOT NULL DEFAULT 0,
        subtotal        REAL    NOT NULL DEFAULT 0,
        FOREIGN KEY (pembelian_id)     REFERENCES pembelian(id)    ON DELETE CASCADE,
        FOREIGN KEY (ukuran_produk_id) REFERENCES ukuran_produk(id)
      )
    ''');

    // 9. KUSTOMER
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kustomer (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        nama       TEXT    NOT NULL,
        telepon    TEXT,
        email      TEXT,
        alamat     TEXT,
        poin       INTEGER NOT NULL DEFAULT 0,
        created_at TEXT    NOT NULL,
        updated_at TEXT
      )
    ''');

    // 10. METODE TRANSAKSI
    await db.execute('''
      CREATE TABLE IF NOT EXISTS metode_transaksi (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        nama          TEXT    NOT NULL,
        kode          TEXT    NOT NULL UNIQUE,
        deskripsi     TEXT,
        gambar_qris   TEXT,
        is_aktif      INTEGER NOT NULL DEFAULT 1,
        created_at    TEXT    NOT NULL,
        updated_at    TEXT
      )
    ''');

    // 11. PENJUALAN (transaksi kasir)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS penjualan (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        id_faktur           TEXT    NOT NULL UNIQUE,
        user_id             INTEGER NOT NULL,
        kustomer_id         INTEGER,
        metode_pembayaran   TEXT    NOT NULL DEFAULT 'cash',
        total               REAL    NOT NULL DEFAULT 0,
        diskon              REAL    NOT NULL DEFAULT 0,
        jumlah_total        REAL    NOT NULL DEFAULT 0,
        jumlah_pembayaran   REAL    NOT NULL DEFAULT 0,
        jumlah_perubahan    REAL    NOT NULL DEFAULT 0,
        total_modal         REAL    NOT NULL DEFAULT 0,
        total_laba          REAL    NOT NULL DEFAULT 0,
        status              TEXT    NOT NULL DEFAULT 'selesai',
        catatan             TEXT,
        tanggal_penjualan   TEXT    NOT NULL,
        created_at          TEXT    NOT NULL,
        updated_at          TEXT,
        FOREIGN KEY (user_id)     REFERENCES users(id),
        FOREIGN KEY (kustomer_id) REFERENCES kustomer(id)
      )
    ''');

    // 12. BARANG PENJUALAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS barang_penjualan (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        penjualan_id     INTEGER NOT NULL,
        ukuran_produk_id INTEGER NOT NULL,
        qty              INTEGER NOT NULL DEFAULT 1,
        harga            REAL    NOT NULL DEFAULT 0,
        harga_modal      REAL    NOT NULL DEFAULT 0,
        diskon_item      REAL    NOT NULL DEFAULT 0,
        subtotal         REAL    NOT NULL DEFAULT 0,
        FOREIGN KEY (penjualan_id)     REFERENCES penjualan(id)    ON DELETE CASCADE,
        FOREIGN KEY (ukuran_produk_id) REFERENCES ukuran_produk(id)
      )
    ''');

    // 13. RETUR PENJUALAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS retur_penjualan (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        penjualan_id INTEGER NOT NULL,
        user_id      INTEGER NOT NULL,
        no_retur     TEXT    NOT NULL UNIQUE,
        alasan       TEXT,
        total_retur  REAL    NOT NULL DEFAULT 0,
        status       TEXT    NOT NULL DEFAULT 'diproses',
        tanggal_retur TEXT   NOT NULL,
        created_at   TEXT    NOT NULL,
        FOREIGN KEY (penjualan_id) REFERENCES penjualan(id),
        FOREIGN KEY (user_id)      REFERENCES users(id)
      )
    ''');

    // 14. BARANG RETUR PENJUALAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS barang_retur_penjualan (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        retur_penjualan_id  INTEGER NOT NULL,
        ukuran_produk_id    INTEGER NOT NULL,
        qty                 INTEGER NOT NULL DEFAULT 1,
        harga               REAL    NOT NULL DEFAULT 0,
        subtotal            REAL    NOT NULL DEFAULT 0,
        kondisi             TEXT    NOT NULL DEFAULT 'baik',
        FOREIGN KEY (retur_penjualan_id) REFERENCES retur_penjualan(id) ON DELETE CASCADE,
        FOREIGN KEY (ukuran_produk_id)   REFERENCES ukuran_produk(id)
      )
    ''');

    // 15. PERGERAKAN STOK
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pergerakan_stok (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        ukuran_produk_id INTEGER NOT NULL,
        tipe             TEXT    NOT NULL,
        qty              INTEGER NOT NULL,
        stok_sebelum     INTEGER NOT NULL DEFAULT 0,
        stok_sesudah     INTEGER NOT NULL DEFAULT 0,
        referensi_id     INTEGER,
        referensi_tipe   TEXT,
        keterangan       TEXT,
        user_id          INTEGER,
        tanggal          TEXT    NOT NULL,
        created_at       TEXT    NOT NULL,
        FOREIGN KEY (ukuran_produk_id) REFERENCES ukuran_produk(id)
      )
    ''');

    // 16. PENGELUARAN
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pengeluaran (
        id                   INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id              INTEGER NOT NULL,
        judul                TEXT    NOT NULL,
        kategori_pengeluaran TEXT    NOT NULL,
        deskripsi            TEXT,
        jumlah               REAL    NOT NULL DEFAULT 0,
        bukti_foto           TEXT,
        tanggal_pengeluaran  TEXT    NOT NULL,
        created_at           TEXT    NOT NULL,
        updated_at           TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // 17. SHIFT KASIR
    await db.execute('''
      CREATE TABLE IF NOT EXISTS shift_kasir (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id       INTEGER NOT NULL,
        kas_awal      REAL    NOT NULL DEFAULT 0,
        kas_akhir     REAL,
        total_penjualan REAL  NOT NULL DEFAULT 0,
        jumlah_transaksi INTEGER NOT NULL DEFAULT 0,
        waktu_buka    TEXT    NOT NULL,
        waktu_tutup   TEXT,
        status        TEXT    NOT NULL DEFAULT 'buka',
        catatan       TEXT,
        created_at    TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // 18. LAPORAN LABA (snapshot harian)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS laporan_laba (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal             TEXT    NOT NULL UNIQUE,
        total_penjualan     REAL    NOT NULL DEFAULT 0,
        total_modal         REAL    NOT NULL DEFAULT 0,
        total_laba_kotor    REAL    NOT NULL DEFAULT 0,
        total_pengeluaran   REAL    NOT NULL DEFAULT 0,
        laba_bersih         REAL    NOT NULL DEFAULT 0,
        jumlah_transaksi    INTEGER NOT NULL DEFAULT 0,
        total_retur         REAL    NOT NULL DEFAULT 0,
        created_at          TEXT    NOT NULL,
        updated_at          TEXT
      )
    ''');

    // 19. SESSION (offline auth token)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id    INTEGER NOT NULL UNIQUE,
        token      TEXT    NOT NULL,
        created_at TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Indexes for performance
    await db.execute('CREATE INDEX IF NOT EXISTS idx_penjualan_tanggal ON penjualan(tanggal_penjualan)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_penjualan_user ON penjualan(user_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_barang_penjualan_penjualan ON barang_penjualan(penjualan_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_ukuran_produk_produk ON ukuran_produk(produk_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_pergerakan_stok_ukuran ON pergerakan_stok(ukuran_produk_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_pengeluaran_tanggal ON pengeluaran(tanggal_pengeluaran)');

    // Seed initial data
    await _seedData(db);

    debugPrint('✅ All tables created successfully.');
  }

  // ─────────────────────────────────────────────
  // SEED DATA (default records saat pertama install)
  // ─────────────────────────────────────────────
  Future<void> _seedData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Default admin user
    await db.insert('users', {
      'nama': 'Administrator',
      'username': 'admin',
      'password': 'admin123',
      'role': 'admin',
      'is_aktif': 1,
      'created_at': now,
    });

    // Default kasir
    await db.insert('users', {
      'nama': 'Kasir Utama',
      'username': 'kasir',
      'password': 'kasir123',
      'role': 'kasir',
      'is_aktif': 1,
      'created_at': now,
    });

    // Default kategori
    for (final nama in ['Atasan', 'Bawahan', 'Dress', 'Outerwear', 'Aksesoris']) {
      await db.insert('kategori', {'nama': nama, 'created_at': now});
    }

    // Default brand
    for (final nama in ['Rivendell Original', 'No Brand']) {
      await db.insert('brand', {'nama': nama, 'created_at': now});
    }

    // Default metode transaksi
    final metodes = [
      {'nama': 'Tunai', 'kode': 'cash', 'deskripsi': 'Pembayaran tunai'},
      {'nama': 'Transfer Bank', 'kode': 'transfer', 'deskripsi': 'Transfer antar bank'},
      {'nama': 'QRIS', 'kode': 'qris', 'deskripsi': 'Scan QR Code'},
      {'nama': 'Kartu Debit', 'kode': 'debit', 'deskripsi': 'Kartu debit EDC'},
    ];
    for (final m in metodes) {
      await db.insert('metode_transaksi', {
        ...m,
        'is_aktif': 1,
        'created_at': now,
      });
    }

    debugPrint('✅ Seed data inserted.');
  }

  // ─────────────────────────────────────────────
  // GENERIC CRUD HELPERS
  // ─────────────────────────────────────────────

  /// Insert a row and return the new id
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Query all rows from a table
  Future<List<Map<String, dynamic>>> queryAll(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy, limit: limit);
  }

  /// Query by id
  Future<Map<String, dynamic>?> queryById(String table, int id) async {
    final db = await database;
    final results = await db.query(table, where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  /// Update a row by id
  Future<int> update(String table, Map<String, dynamic> data, int id) async {
    final db = await database;
    data['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  /// Delete a row by id
  Future<int> delete(String table, int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  /// Execute a raw SELECT query
  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? args]) async {
    final db = await database;
    return await db.rawQuery(sql, args);
  }

  /// Execute a raw INSERT/UPDATE/DELETE
  Future<int> rawExecute(String sql, [List<dynamic>? args]) async {
    final db = await database;
    return await db.rawInsert(sql, args);
  }

  // ─────────────────────────────────────────────
  // STOK HELPERS
  // ─────────────────────────────────────────────

  /// Kurangi stok ukuran_produk dan catat pergerakan
  Future<bool> kurangiStok({
    required int ukuranProdukId,
    required int qty,
    required String referensiTipe,
    required int referensiId,
    int? userId,
    String keterangan = '',
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.transaction((txn) async {
      final rows = await txn.query('ukuran_produk', where: 'id = ?', whereArgs: [ukuranProdukId]);
      if (rows.isEmpty) return false;

      final stokLama = int.tryParse(rows.first['stok']?.toString() ?? '0') ?? 0;
      if (stokLama < qty) return false;

      final stokBaru = stokLama - qty;
      await txn.update('ukuran_produk', {'stok': stokBaru, 'updated_at': now}, where: 'id = ?', whereArgs: [ukuranProdukId]);

      await txn.insert('pergerakan_stok', {
        'ukuran_produk_id': ukuranProdukId,
        'tipe': 'keluar',
        'qty': qty,
        'stok_sebelum': stokLama,
        'stok_sesudah': stokBaru,
        'referensi_id': referensiId,
        'referensi_tipe': referensiTipe,
        'keterangan': keterangan,
        'user_id': userId,
        'tanggal': now,
        'created_at': now,
      });

      return true;
    });
  }

  /// Tambah stok ukuran_produk dan catat pergerakan
  Future<bool> tambahStok({
    required int ukuranProdukId,
    required int qty,
    required String referensiTipe,
    required int referensiId,
    int? userId,
    String keterangan = '',
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.transaction((txn) async {
      final rows = await txn.query('ukuran_produk', where: 'id = ?', whereArgs: [ukuranProdukId]);
      if (rows.isEmpty) return false;

      final stokLama = int.tryParse(rows.first['stok']?.toString() ?? '0') ?? 0;
      final stokBaru = stokLama + qty;

      await txn.update('ukuran_produk', {'stok': stokBaru, 'updated_at': now}, where: 'id = ?', whereArgs: [ukuranProdukId]);

      await txn.insert('pergerakan_stok', {
        'ukuran_produk_id': ukuranProdukId,
        'tipe': 'masuk',
        'qty': qty,
        'stok_sebelum': stokLama,
        'stok_sesudah': stokBaru,
        'referensi_id': referensiId,
        'referensi_tipe': referensiTipe,
        'keterangan': keterangan,
        'user_id': userId,
        'tanggal': now,
        'created_at': now,
      });

      return true;
    });
  }

  // ─────────────────────────────────────────────
  // DASHBOARD ANALYTICS
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> getDashboardData() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final firstOfMonth = '${today.substring(0, 7)}-01';

    // Hari ini
    final hariIni = await db.rawQuery('''
      SELECT
        COALESCE(SUM(jumlah_total), 0)   AS total_penjualan,
        COALESCE(SUM(total_laba),   0)   AS total_laba,
        COUNT(*)                         AS jumlah_transaksi
      FROM penjualan
      WHERE DATE(tanggal_penjualan) = ? AND status = 'selesai'
    ''', [today]);

    // Bulan ini
    final bulanIni = await db.rawQuery('''
      SELECT
        COALESCE(SUM(jumlah_total), 0) AS total_penjualan,
        COALESCE(SUM(total_laba),   0) AS total_laba,
        COUNT(*)                       AS jumlah_transaksi
      FROM penjualan
      WHERE DATE(tanggal_penjualan) >= ? AND status = 'selesai'
    ''', [firstOfMonth]);

    // Stok menipis
    final stokMenipis = await db.rawQuery('''
      SELECT up.*, p.nama AS produk_nama
      FROM ukuran_produk up
      JOIN produk p ON p.id = up.produk_id
      WHERE up.stok <= up.stok_minimum
      ORDER BY up.stok ASC
      LIMIT 10
    ''');

    return {
      'hari_ini': hariIni.first,
      'bulan_ini': bulanIni.first,
      'stok_menipis': stokMenipis,
    };
  }

  // ─────────────────────────────────────────────
  // LAPORAN
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> getLaporanHarian(String tanggal) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT
        COALESCE(SUM(jumlah_total),  0) AS total_penjualan,
        COALESCE(SUM(total_modal),   0) AS total_modal,
        COALESCE(SUM(total_laba),    0) AS total_laba_kotor,
        COUNT(*)                        AS jumlah_transaksi
      FROM penjualan
      WHERE DATE(tanggal_penjualan) = ? AND status = 'selesai'
    ''', [tanggal]);

    final pengeluaran = await db.rawQuery('''
      SELECT COALESCE(SUM(jumlah), 0) AS total_pengeluaran
      FROM pengeluaran
      WHERE DATE(tanggal_pengeluaran) = ?
    ''', [tanggal]);


    final totalLabaKotor = (result.first['total_laba_kotor'] as num).toDouble();
    final totalPengeluaran = (pengeluaran.first['total_pengeluaran'] as num).toDouble();

    return {
      ...result.first,
      'total_pengeluaran': totalPengeluaran,
      'laba_bersih': totalLabaKotor - totalPengeluaran,
      'total_pembelian': 0.0,
    };
  }

  Future<Map<String, dynamic>> getLaporanBulanan(String tahunBulan) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT
        COALESCE(SUM(jumlah_total), 0) AS total_penjualan,
        COALESCE(SUM(total_modal),  0) AS total_modal,
        COALESCE(SUM(total_laba),   0) AS total_laba_kotor,
        COUNT(*)                       AS jumlah_transaksi
      FROM penjualan
      WHERE strftime('%Y-%m', tanggal_penjualan) = ? AND status = 'selesai'
    ''', [tahunBulan]);

    final pengeluaran = await db.rawQuery('''
      SELECT COALESCE(SUM(jumlah), 0) AS total_pengeluaran
      FROM pengeluaran
      WHERE strftime('%Y-%m', tanggal_pengeluaran) = ?
    ''', [tahunBulan]);

    final pembelian = await db.rawQuery('''
      SELECT COALESCE(SUM(total_bayar), 0) AS total_pembelian
      FROM pembelian
      WHERE strftime('%Y-%m', tanggal_pembelian) = ?
    ''', [tahunBulan]);

    final labaKotor = (result.first['total_laba_kotor'] as num).toDouble();
    final totalPengeluaran = (pengeluaran.first['total_pengeluaran'] as num).toDouble();

    return {
      ...result.first,
      'total_pengeluaran': totalPengeluaran,
      'total_pembelian': pembelian.first['total_pembelian'],
      'laba_bersih': labaKotor - totalPengeluaran,
    };
  }

  // ─────────────────────────────────────────────
  // SPECIFIC SERVICE METHODS
  // ─────────────────────────────────────────────

  Future<int> createPenjualan(Map<String, dynamic> p, List<Map<String, dynamic>> barang) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    // Ensure id_faktur exists
    if (!p.containsKey('id_faktur')) {
      final lastId = Sqflite.firstIntValue(await db.rawQuery('SELECT MAX(id) FROM penjualan')) ?? 0;
      p['id_faktur'] = 'INV-${now.substring(0, 10).replaceAll('-', '')}-${lastId + 1}';
    }
    
    return await db.transaction((txn) async {
      // Calculate total, laba, etc.
      double total = 0;
      double totalModal = 0;
      
      for (var b in barang) {
        final up = await txn.query('ukuran_produk', where: 'id = ?', whereArgs: [b['ukuran_produk_id']]);
        if (up.isNotEmpty) {
          final harga = double.tryParse(up.first['harga_penjualan']?.toString() ?? '0') ?? 0.0;
          final modal = double.tryParse(up.first['harga_pembelian']?.toString() ?? '0') ?? 0.0;
          final qty = int.tryParse(b['qty']?.toString() ?? '0') ?? 0;
          b['harga'] = harga;
          b['harga_modal'] = modal;
          b['subtotal'] = harga * qty;
          
          total += b['subtotal'] as double;
          totalModal += modal * qty;
        }
      }
      
      p['total'] = total;
      final diskon = (p['diskon'] as num?)?.toDouble() ?? 0.0;
      p['jumlah_total'] = total - diskon;
      p['total_modal'] = totalModal;
      p['total_laba'] = p['jumlah_total'] - totalModal;
      
      if (!p.containsKey('created_at')) p['created_at'] = now;
      
      final idPenjualan = await txn.insert('penjualan', p);
      
      for (var b in barang) {
        b['penjualan_id'] = idPenjualan;
        await txn.insert('barang_penjualan', b);
        
        // Kurangi stok
        final ukuranId = int.tryParse(b['ukuran_produk_id'].toString()) ?? 0;
        final qty = int.tryParse(b['qty'].toString()) ?? 0;
        
        final up = await txn.query('ukuran_produk', where: 'id = ?', whereArgs: [ukuranId]);
        if (up.isNotEmpty) {
          final stokLama = int.tryParse(up.first['stok']?.toString() ?? '0') ?? 0;
          final stokBaru = stokLama - qty;
          await txn.update('ukuran_produk', {'stok': stokBaru, 'updated_at': now}, where: 'id = ?', whereArgs: [ukuranId]);
          
          await txn.insert('pergerakan_stok', {
            'ukuran_produk_id': ukuranId,
            'tipe': 'keluar',
            'qty': qty,
            'stok_sebelum': stokLama,
            'stok_sesudah': stokBaru,
            'referensi_id': idPenjualan,
            'referensi_tipe': 'penjualan',
            'keterangan': 'Penjualan ${p['id_faktur']}',
            'user_id': p['user_id'],
            'tanggal': p['tanggal_penjualan'],
            'created_at': now,
          });
        }
      }
      return idPenjualan;
    });
  }

  Future<List<Map<String, dynamic>>> getPenjualanList({String? status, String? tanggalDari, String? tanggalSampai}) async {
    final db = await database;
    String sql = '''
      SELECT p.*, k.nama AS kustomer_nama, u.nama AS user_nama 
      FROM penjualan p
      LEFT JOIN kustomer k ON p.kustomer_id = k.id
      LEFT JOIN users u ON p.user_id = u.id
      WHERE 1=1
    ''';
    List<dynamic> args = [];
    
    if (status != null) {
      sql += ' AND p.status = ?';
      args.add(status);
    }
    if (tanggalDari != null) {
      sql += ' AND DATE(p.tanggal_penjualan) >= ?';
      args.add(tanggalDari);
    }
    if (tanggalSampai != null) {
      sql += ' AND DATE(p.tanggal_penjualan) <= ?';
      args.add(tanggalSampai);
    }
    
    sql += ' ORDER BY p.tanggal_penjualan DESC';
    
    final penjualanRows = await db.rawQuery(sql, args);
    
    // Fetch barang_penjualan for each record
    List<Map<String, dynamic>> result = [];
    for (var row in penjualanRows) {
      final barangRows = await db.rawQuery('''
        SELECT bp.*, up.ukuran, up.warna, up.sku, up.barkode,
               up.harga_pembelian, up.harga_penjualan, up.stok,
               p.nama AS produk_nama, p.gambar AS produk_gambar
        FROM barang_penjualan bp
        LEFT JOIN ukuran_produk up ON bp.ukuran_produk_id = up.id
        LEFT JOIN produk p ON up.produk_id = p.id
        WHERE bp.penjualan_id = ?
      ''', [row['id']]);
      
      result.add({
        ...row,
        'barang_penjualan': barangRows.map((b) => {
          ...b,
          'ukuran_produk': {
            'id': b['ukuran_produk_id'],
            'ukuran': b['ukuran'],
            'warna': b['warna'],
            'sku': b['sku'],
            'barkode': b['barkode'],
            'harga_pembelian': b['harga_pembelian'],
            'harga_penjualan': b['harga_penjualan'],
            'stok': b['stok'],
            'produk': {
              'nama': b['produk_nama'],
              'gambar': b['produk_gambar'],
            },
          },
        }).toList(),
      });
    }
    
    return result;
  }

  Future<List<Map<String, dynamic>>> getPembelianList({String? status}) async {
    final db = await database;
    if (status != null) {
      return await db.rawQuery('SELECT p.*, s.nama AS pemasok_nama FROM pembelian p LEFT JOIN pemasok s ON p.pemasok_id = s.id WHERE p.status = ? ORDER BY p.tanggal_pembelian DESC', [status]);
    }
    return await db.rawQuery('SELECT p.*, s.nama AS pemasok_nama FROM pembelian p LEFT JOIN pemasok s ON p.pemasok_id = s.id ORDER BY p.tanggal_pembelian DESC');
  }

  Future<int> insertPembelian(Map<String, dynamic> p, List<Map<String, dynamic>> barang) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return await db.transaction((txn) async {
      final idPembelian = await txn.insert('pembelian', p);
      for (var b in barang) {
        b['pembelian_id'] = idPembelian;
        await txn.insert('barang_pembelian', b);
        
        // Tambah stok if status selesai
        if (p['status'] == 'selesai') {
           final ukuranId = int.tryParse(b['ukuran_produk_id'].toString()) ?? 0;
           final qty = int.tryParse(b['qty'].toString()) ?? 0;
           
           final up = await txn.query('ukuran_produk', where: 'id = ?', whereArgs: [ukuranId]);
           if (up.isNotEmpty) {
             final stokLama = int.tryParse(up.first['stok']?.toString() ?? '0') ?? 0;
             final stokBaru = stokLama + qty;
             await txn.update('ukuran_produk', {'stok': stokBaru, 'updated_at': now}, where: 'id = ?', whereArgs: [ukuranId]);
             
             await txn.insert('pergerakan_stok', {
               'ukuran_produk_id': ukuranId,
               'tipe': 'masuk',
               'qty': qty,
               'stok_sebelum': stokLama,
               'stok_sesudah': stokBaru,
               'referensi_id': idPembelian,
               'referensi_tipe': 'pembelian',
               'keterangan': 'Pembelian ${p['no_pembelian']}',
               'user_id': p['user_id'],
               'tanggal': p['tanggal_pembelian'],
               'created_at': now,
             });
           }
        }
      }
      return idPembelian;
    });
  }

  Future<List<Map<String, dynamic>>> getKustomerList({String? search}) async {
    final db = await database;
    if (search != null && search.isNotEmpty) {
      return await db.query('kustomer', where: 'nama LIKE ?', whereArgs: ['%$search%'], orderBy: 'nama ASC');
    }
    return await db.query('kustomer', orderBy: 'nama ASC');
  }

  Future<int> insertKustomer(Map<String, dynamic> data) => insert('kustomer', data);
  Future<int> updateKustomer(int id, Map<String, dynamic> data) => update('kustomer', data, id);
  Future<int> deleteKustomer(int id) => delete('kustomer', id);

  Future<List<Map<String, dynamic>>> getPemasokList() async {
    final db = await database;
    return await db.query('pemasok', orderBy: 'nama ASC');
  }

  Future<int> insertPemasok(Map<String, dynamic> data) => insert('pemasok', data);
  Future<int> updatePemasok(int id, Map<String, dynamic> data) => update('pemasok', data, id);
  Future<int> deletePemasok(int id) => delete('pemasok', id);

  Future<List<Map<String, dynamic>>> getPengeluaranList({String? tanggalDari, String? tanggalSampai}) async {
    final db = await database;
    String where = '';
    List<dynamic> args = [];
    if (tanggalDari != null) {
      where = 'DATE(tanggal_pengeluaran) >= ?';
      args.add(tanggalDari);
    }
    if (tanggalSampai != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'DATE(tanggal_pengeluaran) <= ?';
      args.add(tanggalSampai);
    }
    return await db.query('pengeluaran', where: where.isNotEmpty ? where : null, whereArgs: args.isNotEmpty ? args : null, orderBy: 'tanggal_pengeluaran DESC');
  }

  Future<int> insertPengeluaran(Map<String, dynamic> data) => insert('pengeluaran', data);
  
  Future<List<Map<String, dynamic>>> getProdukList({String? search, int? kategoriId, int? brandId}) async {
    final db = await database;
    String sql = 'SELECT p.*, k.nama AS kategori_nama, b.nama AS brand_nama FROM produk p LEFT JOIN kategori k ON p.kategori_id = k.id LEFT JOIN brand b ON p.brand_id = b.id WHERE 1=1';
    List<dynamic> args = [];
    if (search != null && search.isNotEmpty) {
      sql += ' AND p.nama LIKE ?';
      args.add('%$search%');
    }
    if (kategoriId != null) {
      sql += ' AND p.kategori_id = ?';
      args.add(kategoriId);
    }
    if (brandId != null) {
      sql += ' AND p.brand_id = ?';
      args.add(brandId);
    }
    sql += ' ORDER BY p.nama ASC';
    
    final produks = await db.rawQuery(sql, args);
    // Fetch variants manually
    List<Map<String, dynamic>> result = [];
    for (var p in produks) {
      final varians = await db.query('ukuran_produk', where: 'produk_id = ?', whereArgs: [p['id']]);
      result.add({
        ...p,
        'ukuran': varians,
      });
    }
    return result;
  }
  
  Future<List<Map<String, dynamic>>> getKategoriList() => queryAll('kategori', orderBy: 'nama ASC');
  Future<List<Map<String, dynamic>>> getBrandList() => queryAll('brand', orderBy: 'nama ASC');
  Future<List<Map<String, dynamic>>> getMetodeTransaksiList() => queryAll('metode_transaksi', orderBy: 'nama ASC');
  
  Future<List<Map<String, dynamic>>> getStokMenipis() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT up.*, p.nama AS produk_nama, p.gambar AS produk_gambar
      FROM ukuran_produk up
      JOIN produk p ON p.id = up.produk_id
      WHERE up.stok <= up.stok_minimum
      ORDER BY up.stok ASC
    ''');
  }
  // ─────────────────────────────────────────────
  Future<void> resetDB() async {
    debugPrint('🔴 Resetting database...');
    _database = null;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pos.db');
    await deleteDatabase(path);
    debugPrint('🔴 Database deleted. Will be recreated on next access.');
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}