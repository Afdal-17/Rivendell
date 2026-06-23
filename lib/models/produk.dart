import 'kategori.dart';
import 'brand.dart';
import 'ukuran_produk.dart';

class Produk {
  final int id;
  final int kategoriId;
  final int? brandId;
  final String nama;
  final String kode;
  final String? deskripsi;
  final String? gambar;
  final Kategori? kategori;
  final Brand? brand;
  final List<UkuranProduk>? ukuranProduk;

  Produk({
    required this.id,
    required this.kategoriId,
    this.brandId,
    required this.nama,
    required this.kode,
    this.deskripsi,
    this.gambar,
    this.kategori,
    this.brand,
    this.ukuranProduk,
  });

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      kategoriId: json['kategori_id'] is int ? json['kategori_id'] : int.tryParse(json['kategori_id']?.toString() ?? '0') ?? 0,
      brandId: json['brand_id'] != null ? (json['brand_id'] is int ? json['brand_id'] : int.tryParse(json['brand_id'].toString())) : null,
      nama: json['nama'] ?? '',
      kode: json['kode'] ?? '',
      deskripsi: json['deskripsi'],
      gambar: json['gambar'],
      kategori: json['kategori'] != null ? Kategori.fromJson(json['kategori']) : null,
      brand: json['brand'] != null ? Brand.fromJson(json['brand']) : null,
      ukuranProduk: (json['ukuran_produk'] ?? json['ukuran']) != null
          ? ((json['ukuran_produk'] ?? json['ukuran']) as List).map((e) => UkuranProduk.fromJson(e)).toList()
          : null,
    );
  }

  /// Harga terendah dari semua ukuran
  double get hargaTerendah {
    if (ukuranProduk == null || ukuranProduk!.isEmpty) return 0;
    return ukuranProduk!.map((u) => u.hargaPenjualan).reduce((a, b) => a < b ? a : b);
  }

  /// Total stok dari semua ukuran
  int get totalStok {
    if (ukuranProduk == null || ukuranProduk!.isEmpty) return 0;
    return ukuranProduk!.fold(0, (sum, u) => sum + u.stok);
  }

  /// Gambar URL lengkap
  String? get gambarUrl {
    if (gambar == null) return null;
    return gambar;
  }
}
