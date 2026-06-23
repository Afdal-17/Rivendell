import 'ukuran_produk.dart';

class Pembelian {
  final int id;
  final int pemasokId;
  final int userId;
  final String noPembelian;
  final double totalBayar;
  final double totalHarga;
  final double diskon;
  final String status;
  final String tanggalPembelian;
  final String? catatan;
  final String? pemasokNama;
  final String? userNama;
  final List<BarangPembelian>? barangPembelian;

  Pembelian({
    required this.id, required this.pemasokId, required this.userId,
    required this.noPembelian, required this.totalBayar, required this.totalHarga,
    required this.diskon, required this.status, required this.tanggalPembelian,
    this.catatan, this.pemasokNama, this.userNama, this.barangPembelian,
  });

  factory Pembelian.fromJson(Map<String, dynamic> json) {
    return Pembelian(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      pemasokId: json['pemasok_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      noPembelian: json['no_pembelian'] ?? json['nomor_faktur'] ?? '',
      totalBayar: double.tryParse(json['total_bayar']?.toString() ?? json['total']?.toString() ?? '0') ?? 0,
      totalHarga: double.tryParse(json['total_harga']?.toString() ?? '0') ?? 0,
      diskon: double.tryParse(json['diskon']?.toString() ?? '0') ?? 0,
      status: json['status'] ?? '',
      tanggalPembelian: json['tanggal_pembelian'] ?? '',
      catatan: json['catatan'],
      pemasokNama: json['pemasok_nama'] ?? (json['pemasok'] != null ? json['pemasok']['nama'] : null),
      userNama: json['user_nama'] ?? (json['user'] != null ? json['user']['nama'] : null),
      barangPembelian: json['barang_pembelian'] != null
          ? (json['barang_pembelian'] as List).map((e) => BarangPembelian.fromJson(e)).toList()
          : null,
    );
  }
}

class BarangPembelian {
  final int id;
  final int ukuranProdukId;
  final int produkId;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;
  final UkuranProduk? ukuranProduk;

  BarangPembelian({
    required this.id, required this.ukuranProdukId, required this.produkId, 
    required this.jumlah, required this.hargaSatuan, required this.subtotal, 
    this.ukuranProduk
  });

  factory BarangPembelian.fromJson(Map<String, dynamic> json) {
    return BarangPembelian(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      ukuranProdukId: json['ukuran_id'] ?? json['ukuran_produk_id'] ?? 0,
      produkId: json['produk_id'] ?? 0,
      jumlah: json['jumlah'] ?? json['qty'] ?? 0,
      hargaSatuan: double.tryParse(json['harga_satuan']?.toString() ?? json['harga']?.toString() ?? '0') ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      ukuranProduk: json['ukuran_produk'] != null ? UkuranProduk.fromJson(json['ukuran_produk']) : null,
    );
  }
}
