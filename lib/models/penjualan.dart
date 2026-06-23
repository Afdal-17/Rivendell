import 'ukuran_produk.dart';

class Penjualan {
  final int id;
  final String idFaktur;
  final int? kustomerId;
  final int userId;
  final double total;
  final double diskon;
  final double jumlahTotal;
  final String metodePembayaran;
  final double jumlahPembayaran;
  final double jumlahPerubahan;
  final String status;
  final double totalModal;
  final double totalLaba;
  final String tanggalPenjualan;
  final String? kustomerNama;
  final String? userNama;
  final List<BarangPenjualan>? barangPenjualan;

  Penjualan({
    required this.id,
    required this.idFaktur,
    this.kustomerId,
    required this.userId,
    required this.total,
    required this.diskon,
    required this.jumlahTotal,
    required this.metodePembayaran,
    required this.jumlahPembayaran,
    required this.jumlahPerubahan,
    required this.status,
    required this.totalModal,
    required this.totalLaba,
    required this.tanggalPenjualan,
    this.kustomerNama,
    this.userNama,
    this.barangPenjualan,
  });

  int get itemCount => barangPenjualan?.fold<int>(0, (sum, item) => sum + item.qty) ?? 0;

  factory Penjualan.fromJson(Map<String, dynamic> json) {
    // Handle kustomer_nama: supports both nested JSON and flat SQLite field
    String? kNama;
    if (json['kustomer_nama'] != null) {
      kNama = json['kustomer_nama'].toString();
    } else if (json['kustomer'] != null && json['kustomer'] is Map) {
      kNama = json['kustomer']['nama'];
    }

    // Handle user_nama: supports both nested JSON and flat SQLite field
    String? uNama;
    if (json['user_nama'] != null) {
      uNama = json['user_nama'].toString();
    } else if (json['user'] != null && json['user'] is Map) {
      uNama = json['user']['nama'];
    }

    return Penjualan(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      idFaktur: json['id_faktur'] ?? '',
      kustomerId: json['kustomer_id'],
      userId: json['user_id'] ?? 0,
      total: double.tryParse(json['total']?.toString() ?? '0') ?? 0,
      diskon: double.tryParse(json['diskon']?.toString() ?? '0') ?? 0,
      jumlahTotal: double.tryParse(json['jumlah_total']?.toString() ?? '0') ?? 0,
      metodePembayaran: json['metode_pembayaran'] ?? '',
      jumlahPembayaran: double.tryParse(json['jumlah_pembayaran']?.toString() ?? '0') ?? 0,
      jumlahPerubahan: double.tryParse(json['jumlah_perubahan']?.toString() ?? '0') ?? 0,
      status: json['status'] ?? '',
      totalModal: double.tryParse(json['total_modal']?.toString() ?? '0') ?? 0,
      totalLaba: double.tryParse(json['total_laba']?.toString() ?? '0') ?? 0,
      tanggalPenjualan: json['tanggal_penjualan'] ?? '',
      kustomerNama: kNama,
      userNama: uNama,
      barangPenjualan: json['barang_penjualan'] != null
          ? (json['barang_penjualan'] as List).map((e) => BarangPenjualan.fromJson(e)).toList()
          : null,
    );
  }
}

class BarangPenjualan {
  final int id;
  final int penjualanId;
  final int ukuranProdukId;
  final int qty;
  final double harga;
  final double subtotal;
  final UkuranProduk? ukuranProduk;
  final String? produkNama;

  BarangPenjualan({
    required this.id,
    required this.penjualanId,
    required this.ukuranProdukId,
    required this.qty,
    required this.harga,
    required this.subtotal,
    this.ukuranProduk,
    this.produkNama,
  });

  factory BarangPenjualan.fromJson(Map<String, dynamic> json) {
    final ukuran = json['ukuran_produk'] != null ? UkuranProduk.fromJson(json['ukuran_produk']) : null;
    String? pNama;
    if (json['ukuran_produk'] != null && json['ukuran_produk']['produk'] != null) {
      pNama = json['ukuran_produk']['produk']['nama'];
    }
    return BarangPenjualan(
      id: json['id'],
      penjualanId: json['penjualan_id'] ?? 0,
      ukuranProdukId: json['ukuran_produk_id'] ?? 0,
      qty: json['qty'] ?? 0,
      harga: double.tryParse(json['harga']?.toString() ?? '0') ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      ukuranProduk: ukuran,
      produkNama: pNama,
    );
  }
}

/// Item keranjang belanja (belum disimpan ke API)
class CartItem {
  final UkuranProduk ukuranProduk;
  final String produkNama;
  final String? gambarUrl;
  int qty;

  CartItem({required this.ukuranProduk, required this.produkNama, this.gambarUrl, this.qty = 1});

  double get subtotal => ukuranProduk.hargaPenjualan * qty;
}
