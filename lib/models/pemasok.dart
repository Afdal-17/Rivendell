class Pemasok {
  final int id;
  final String nama;
  final String telepon;
  final String alamat;
  final int? pembelianCount;

  Pemasok({required this.id, required this.nama, required this.telepon, required this.alamat, this.pembelianCount});

  factory Pemasok.fromJson(Map<String, dynamic> json) {
    return Pemasok(
      id: json['id'],
      nama: json['nama'] ?? '',
      telepon: json['telepon'] ?? '',
      alamat: json['alamat'] ?? '',
      pembelianCount: json['pembelian_count'],
    );
  }

  Map<String, dynamic> toJson() => {'nama': nama, 'telepon': telepon, 'alamat': alamat};
}
