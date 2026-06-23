class MetodeTransaksi {
  final int id;
  final String nama;
  final String kode;
  final String? deskripsi;
  final String? gambarQris;
  final String? gambarQrisUrl;
  final bool isAktif;
  final String? createdAt;

  MetodeTransaksi({
    required this.id,
    required this.nama,
    required this.kode,
    this.deskripsi,
    this.gambarQris,
    this.gambarQrisUrl,
    required this.isAktif,
    this.createdAt,
  });

  factory MetodeTransaksi.fromJson(Map<String, dynamic> json) {
    return MetodeTransaksi(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      kode: json['kode'] ?? '',
      deskripsi: json['deskripsi'],
      gambarQris: json['gambar_qris'],
      gambarQrisUrl: json['gambar_qris_url'],
      isAktif: json['is_aktif'] == true || json['is_aktif'] == 1,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'kode': kode,
    'deskripsi': deskripsi,
    'gambar_qris': gambarQris,
    'gambar_qris_url': gambarQrisUrl,
    'is_aktif': isAktif,
    'created_at': createdAt,
  };
}
