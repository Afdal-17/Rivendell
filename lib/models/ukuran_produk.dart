class UkuranProduk {
  final int id;
  final int produkId;
  final String sku;
  final String ukuran;
  final String warna;
  final int stok;
  final int stokMinimum;
  final double hargaPembelian;
  final double hargaPenjualan;
  final String barkode;
  final String? produkNama; // from nested relation

  UkuranProduk({
    required this.id,
    required this.produkId,
    required this.sku,
    required this.ukuran,
    required this.warna,
    required this.stok,
    required this.stokMinimum,
    required this.hargaPembelian,
    required this.hargaPenjualan,
    required this.barkode,
    this.produkNama,
  });

  factory UkuranProduk.fromJson(Map<String, dynamic> json) {
    return UkuranProduk(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      produkId: json['produk_id'] is int ? json['produk_id'] : int.tryParse(json['produk_id']?.toString() ?? '0') ?? 0,
      sku: json['sku'] ?? '',
      ukuran: json['ukuran'] ?? '',
      warna: json['warna'] ?? '',
      stok: json['stok'] is int ? json['stok'] : int.tryParse(json['stok']?.toString() ?? '0') ?? 0,
      stokMinimum: json['stok_minimum'] is int ? json['stok_minimum'] : int.tryParse(json['stok_minimum']?.toString() ?? '0') ?? 0,
      hargaPembelian: double.tryParse(json['harga_pembelian']?.toString() ?? '0') ?? 0,
      hargaPenjualan: double.tryParse(json['harga_penjualan']?.toString() ?? '0') ?? 0,
      barkode: json['barkode'] ?? '',
      produkNama: json['produk'] != null ? json['produk']['nama'] : null,
    );
  }

  bool get stokMenipis => stok <= stokMinimum;

  String get label => '$ukuran - $warna';
}
