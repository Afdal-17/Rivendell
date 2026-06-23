
class User {
  final int id;
  final String nama;
  final String username;
  final String? fotoProfil;
  final String? fotoProfilUrl;
  final String? createdAt;
  final String role;

  User({
    required this.id,
    required this.nama,
    required this.username,
    this.fotoProfil,
    this.fotoProfilUrl,
    this.createdAt,
    this.role = 'kasir',
  });

  bool get isAdmin => role == 'admin';
  bool get isKasir => role == 'kasir';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      username: json['username'] ?? '',
      fotoProfil: json['foto_profil'],
      fotoProfilUrl: json['foto_profil_url'],
      createdAt: json['created_at'],
      role: json['role'] ?? 'kasir',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'username': username,
    'foto_profil': fotoProfil,
    'foto_profil_url': fotoProfilUrl,
    'created_at': createdAt,
    'role': role,
  };

  User copyWith({String? nama, String? username, String? fotoProfil, String? fotoProfilUrl}) {
    return User(
      id: id,
      nama: nama ?? this.nama,
      username: username ?? this.username,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      fotoProfilUrl: fotoProfilUrl ?? this.fotoProfilUrl,
      createdAt: createdAt,
      role: role,
    );
  }
}
