import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Kontrak akses data kos agar provider dapat diuji tanpa koneksi jaringan.
abstract class KosRepository {
  Future<List<Kos>> fetchAll();
}

/// Implementasi [KosRepository] menggunakan tabel `kos_listings` di Supabase.
class SupabaseKosRepository implements KosRepository {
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
}
