class Pengeluaran {
  final int id;
  final String judul;
  final String? deskripsi;
  final String kategoriPengeluaran;
  final double jumlah;
  final String tanggalPengeluaran;

  Pengeluaran({
    required this.id,
    required this.judul,
    this.deskripsi,
    required this.kategoriPengeluaran,
    required this.jumlah,
    required this.tanggalPengeluaran,
  });

  factory Pengeluaran.fromJson(Map<String, dynamic> json) {
    return Pengeluaran(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? json['catatan'],
      kategoriPengeluaran: json['kategori_pengeluaran'] ?? 'Lainnya',
      jumlah: double.tryParse(json['jumlah']?.toString() ?? '0') ?? 0,
      tanggalPengeluaran: json['tanggal_pengeluaran'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'judul': judul, 
    'deskripsi': deskripsi, 
    'kategori_pengeluaran': kategoriPengeluaran,
    'jumlah': jumlah, 
    'tanggal_pengeluaran': tanggalPengeluaran,
  };
}
