import 'package:supabase_flutter/supabase_flutter.dart';

/// Ringkasan identitas pemilik kos yang sedang login.
class OwnerUser {
  const OwnerUser({required this.id, required this.email});

  final String id;
  final String email;
}

/// Kontrak layanan autentikasi pemilik kos.
abstract class AuthRepository {
  OwnerUser? get currentUser;
  Stream<OwnerUser?> get authStateChanges;
  Future<OwnerUser> signIn({required String email, required String password});
  Future<OwnerUser> signUp({required String email, required String password});
  Future<void> signOut();
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  OwnerUser? _mapUser(User? user) {
    if (user == null) return null;
    return OwnerUser(id: user.id, email: user.email ?? '');
  }

  @override
  OwnerUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<OwnerUser?> get authStateChanges =>
      _client.auth.onAuthStateChange.map((event) => _mapUser(event.session?.user));

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = _mapUser(response.user);
    if (user == null) {
      throw const AuthException('Login gagal. Periksa email dan password Anda.');
    }
    return user;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    final user = _mapUser(response.user);
    if (user == null || response.session == null) {
      throw const AuthException(
        'Akun dibuat, namun sesi belum aktif. Pastikan Confirm email dimatikan di Supabase Auth atau verifikasi email Anda.',
      );
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
