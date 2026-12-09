import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Data masukan terstruktur untuk membuat atau mengubah listing kos.
class KosPayload {
  const KosPayload({
    required this.name,
    required this.area,
    required this.kosType,
    required this.price,
    required this.availableRooms,
    required this.facilities,
    required this.description,
    required this.contactPhone,
  });

  final String name;
  final String area;
  final String kosType;
  final int price;
  final int availableRooms;
  final List<String> facilities;
  final String description;
  final String contactPhone;

  Map<String, dynamic> toJson() {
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

/// Kontrak baca data kos.
abstract class KosRepository {
  Future<List<Kos>> fetchAll();
}

/// Kontrak tulis data kos (tambah, ubah, hapus) untuk pemilik terautentikasi.
abstract class KosWriteRepository {
  Future<Kos> createKos(KosPayload input, {required String ownerId});
  Future<Kos> updateKos(String id, KosPayload input);
  Future<void> deleteKos(String id);
}

/// Implementasi [KosRepository] dan [KosWriteRepository] dengan Supabase.
class SupabaseKosRepository implements KosRepository, KosWriteRepository {
  SupabaseKosRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Kos>> fetchAll() async {
    final response = await _client
        .from('kos_listings')
        .select()
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  @override
  Future<Kos> createKos(KosPayload input, {required String ownerId}) async {
    final payload = {...input.toJson(), 'owner_id': ownerId};
    final row = await _client
        .from('kos_listings')
        .insert(payload)
        .select()
        .single();
    return Kos.fromJson(Map<String, dynamic>.from(row));
  }

  @override
  Future<Kos> updateKos(String id, KosPayload input) async {
    final rows = await _client
        .from('kos_listings')
        .update(input.toJson())
        .eq('id', id)
        .select();

    final list = rows as List<dynamic>;
    if (list.isEmpty) {
      throw StateError(
        'Akses ditolak atau data tidak ditemukan. Hanya pemilik kos yang berhak mengubah data ini.',
      );
    }
    return Kos.fromJson(Map<String, dynamic>.from(list.first as Map));
  }

  @override
  Future<void> deleteKos(String id) async {
    final rows = await _client
        .from('kos_listings')
        .delete()
        .eq('id', id)
        .select();

    final list = rows as List<dynamic>;
    if (list.isEmpty) {
      throw StateError(
        'Akses ditolak atau data tidak ditemukan. Hanya pemilik kos yang berhak menghapus data ini.',
      );
    }
  }
}
