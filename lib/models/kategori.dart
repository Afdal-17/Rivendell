class Kategori {
  final int id;
  final String nama;
  final String? deskripsi;
  final int? produkCount;

  Kategori({required this.id, required this.nama, this.deskripsi, this.produkCount});

  factory Kategori.fromJson(Map<String, dynamic> json) {
    return Kategori(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      deskripsi: json['deskripsi'],
      produkCount: json['produk_count'] != null ? int.tryParse(json['produk_count'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {'nama': nama, 'deskripsi': deskripsi};
}
