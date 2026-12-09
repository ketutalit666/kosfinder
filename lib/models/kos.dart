/// Pilihan tipe kos yang didukung versi 1.
const List<String> kKosTypes = ['Putra', 'Putri', 'Campur'];

/// Pilihan fasilitas standar pada filter dan form kos.
const List<String> kStandardFacilities = [
  'WiFi',
  'AC',
  'KM Dalam',
  'Parkir',
  'Kasur',
  'Dapur',
];

/// Model data satu listing kos dari tabel `kos_listings`.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.area,
    required this.kosType,
    required this.price,
    required this.availableRooms,
    required this.facilities,
    required this.description,
    required this.contactPhone,
    this.createdAt,
    this.updatedAt,
  });

  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawFacilities = json['facilities'];
    final parsedFacilities = rawFacilities is List
        ? rawFacilities.map((item) => item.toString()).toList()
        : const <String>[];

    return Kos(
      id: (json['id'] ?? '').toString(),
      ownerId: (json['owner_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      kosType: (json['kos_type'] ?? 'Campur').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      facilities: parsedFacilities,
      description: (json['description'] ?? '').toString(),
      contactPhone: (json['contact_phone'] ?? '').toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  final String id;
  final String ownerId;
  final String name;
  final String area;
  final String kosType;
  final int price;
  final int availableRooms;
  final List<String> facilities;
  final String description;
  final String contactPhone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isFull => availableRooms <= 0;

  String get availabilityLabel =>
      isFull ? 'Penuh' : 'Tersedia $availableRooms kamar';

  Map<String, dynamic> toPayloadJson() {
    return {
      'name': name.trim(),
      'area': area.trim(),
      'kos_type': kosType,
      'price': price,
      'available_rooms': availableRooms,
      'facilities': facilities,
      'description': description.trim(),
      'contact_phone': contactPhone.trim(),
    };
  }
}
