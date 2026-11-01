class ProfileModel {
  final String id;
  final String fullName;
  final String? phone;
  final String? nim;
  final String kategori; // 'mahasiswa_ubsi' | 'umum'
  final String role; // 'admin' | 'user'
  final String? avatarUrl;
  final DateTime? createdAt;

  ProfileModel({
    required this.id,
    required this.fullName,
    this.phone,
    this.nim,
    required this.kategori,
    required this.role,
    this.avatarUrl,
    this.createdAt,
  });

  bool get isMahasiswa => kategori == 'mahasiswa_ubsi';
  bool get isAdmin => role == 'admin';

  String get displayCategory => isMahasiswa ? 'Mahasiswa UBSI' : 'Orang Umum';

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Pengguna',
      phone: json['phone'] as String?,
      nim: json['nim'] as String?,
      kategori: json['kategori'] as String? ?? 'umum',
      role: json['role'] as String? ?? 'user',
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'nim': nim,
      'kategori': kategori,
      'role': role,
      'avatar_url': avatarUrl,
    };
  }
}
