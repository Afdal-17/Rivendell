class Kustomer {
  final int id;
  final String nama;
  final String? telepon;
  final String? alamat;
  final int poin;

  Kustomer({required this.id, required this.nama, this.telepon, this.alamat, this.poin = 0});

  factory Kustomer.fromJson(Map<String, dynamic> json) {
    return Kustomer(
      id: json['id'],
      nama: json['nama'] ?? '',
      telepon: json['telepon'],
      alamat: json['alamat'],
      poin: json['poin'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'nama': nama, 'telepon': telepon, 'alamat': alamat, 'poin': poin};
}
