class Brand {
  final int id;
  final String nama;
  final int? produkCount;

  Brand({required this.id, required this.nama, this.produkCount});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      produkCount: json['produk_count'] != null ? int.tryParse(json['produk_count'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {'nama': nama};
}
