import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // === PENGATURAN KONEKSI API ===
  // 1. Web (Chrome): pakai localhost
  // 2. Android Emulator: pakai 10.0.2.2
  // 3. Android Device Asli (Fisik): Pakai IP Address WiFi komputer/laptop (contoh: 192.168.1.5)
  
  // Ganti IP ini dengan IP Local komputer Anda jika melakukan test di HP asli
  static const String _physicalDeviceIp = '192.168.100.226'; 
  
  // Ubah isPhysicalDevice ke `true` jika Anda mendebug langsung ke HP Android Asli via USB/WiFi.
  static const bool isPhysicalDevice = true;

  static String get baseHost {
    if (kIsWeb) return 'http://localhost:8000';
    if (isPhysicalDevice) return 'http://$_physicalDeviceIp:8000';
    return 'http://10.0.2.2:8000';
  }

  static String get baseUrl => '$baseHost/api';

  static String getStorageUrl(String path) {
    if (path.isEmpty) return path;
    if (path.startsWith('http')) {
      // Fix if backend returns http://localhost without port 8000
      if (path.startsWith('http://localhost/')) {
        return path.replaceFirst('http://localhost/', '$baseHost/');
      }
      return path;
    }
    if (!path.startsWith('/')) path = '/$path';
    return '$baseHost$path';
  }

  // Auth
  static String get login => '$baseUrl/login';
  static String get register => '$baseUrl/register';
  static String get logout => '$baseUrl/logout';
  static String get profile => '$baseUrl/profile';
  static String get profileUpdate => '$baseUrl/profile/update';
  static String get switchRole => '$baseUrl/profile/switch-role';

  // Master Data
  static String get kategori => '$baseUrl/kategori';
  static String get brand => '$baseUrl/brand';
  static String get produk => '$baseUrl/produk';
  static String get ukuranProduk => '$baseUrl/ukuran-produk';
  static String get pemasok => '$baseUrl/pemasok';
  static String get kustomer => '$baseUrl/kustomer';

  // Metode Transaksi
  static String get metodeTransaksi => '$baseUrl/metode-transaksi';

  // Transaksi
  static String get pembelian => '$baseUrl/pembelian';
  static String get penjualan => '$baseUrl/penjualan';
  static String get returPenjualan => '$baseUrl/retur-penjualan';
  static String get pengeluaran => '$baseUrl/pengeluaran';
  static String get pergerakanStok => '$baseUrl/pergerakan-stok';

  // Shift Kasir
  static String get shiftKasir => '$baseUrl/shift-kasir';
  static String get shiftKasirAktif => '$baseUrl/shift-kasir/aktif';
  static String get shiftKasirBuka => '$baseUrl/shift-kasir/buka';
  static String get shiftKasirTutup => '$baseUrl/shift-kasir/tutup';

  // Laporan
  static String get laporanDashboard => '$baseUrl/laporan/dashboard';
  static String get laporanHarian => '$baseUrl/laporan/harian';
  static String get laporanBulanan => '$baseUrl/laporan/bulanan';
  static String get laporanLaba => '$baseUrl/laporan/laba';
}

