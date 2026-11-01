class FieldModel {
  static const int nightStartHour = 18;

  final String id;
  final String name;
  final String type; // 'futsal' | 'badminton' | 'basket' | 'voli' | 'padel'
  final bool isIndoor;
  final double rating;
  final String location;
  final String? description;
  final String? imageUrl;
  final int hargaUmum;
  final int hargaMahasiswa;
  final int hargaMalamUmum;
  final int hargaMalamMahasiswa;
  final bool isActive;

  FieldModel({
    required this.id,
    required this.name,
    required this.type,
    required this.isIndoor,
    required this.rating,
    required this.location,
    this.description,
    this.imageUrl,
    required this.hargaUmum,
    required this.hargaMahasiswa,
    this.hargaMalamUmum = 0,
    this.hargaMalamMahasiswa = 0,
    required this.isActive,
  });

  int getPrice(bool isMahasiswa) => isMahasiswa ? hargaMahasiswa : hargaUmum;

  int getNightPrice(bool isMahasiswa) {
    final nightPrice = isMahasiswa ? hargaMalamMahasiswa : hargaMalamUmum;
    return nightPrice > 0 ? nightPrice : getPrice(isMahasiswa);
  }

  int getPriceForHour(bool isMahasiswa, int hour) {
    return hour >= nightStartHour
        ? getNightPrice(isMahasiswa)
        : getPrice(isMahasiswa);
  }

  int calculatePrice({
    required bool isMahasiswa,
    required int startHour,
    required int endHour,
  }) {
    var total = 0;
    for (var hour = startHour; hour < endHour; hour++) {
      total += getPriceForHour(isMahasiswa, hour);
    }
    return total;
  }

  String get typeDisplayName {
    switch (type) {
      case 'futsal':
        return 'Futsal';
      case 'badminton':
        return 'Badminton';
      case 'basket':
        return 'Basket';
      case 'voli':
        return 'Voli';
      case 'padel':
        return 'Padel';
      default:
        return type.toUpperCase();
    }
  }

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, int fallback) {
      if (val == null) return fallback;
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    double parseDouble(dynamic val, double fallback) {
      if (val == null) return fallback;
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? fallback;
      return fallback;
    }

    return FieldModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Lapangan',
      type: json['type'] as String? ?? 'futsal',
      isIndoor: json['is_indoor'] as bool? ?? true,
      rating: parseDouble(json['rating'], 4.8),
      location: json['location'] as String? ?? 'UBSI Tegal',
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      hargaUmum: parseInt(json['harga_umum'], 100000),
      hargaMahasiswa: parseInt(json['harga_mahasiswa'], 30000),
      hargaMalamUmum: parseInt(json['harga_malam_umum'], 0),
      hargaMalamMahasiswa: parseInt(json['harga_malam_mahasiswa'], 0),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'is_indoor': isIndoor,
      'rating': rating,
      'location': location,
      'description': description,
      'image_url': imageUrl,
      'harga_umum': hargaUmum,
      'harga_mahasiswa': hargaMahasiswa,
      'harga_malam_umum': hargaMalamUmum,
      'harga_malam_mahasiswa': hargaMalamMahasiswa,
      'is_active': isActive,
    };
  }
}
