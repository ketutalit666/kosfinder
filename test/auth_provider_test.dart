import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.shouldFail = false});

  final bool shouldFail;
  final _controller = StreamController<OwnerUser?>.broadcast();
  OwnerUser? _user;

  @override
  OwnerUser? get currentUser => _user;

  @override
  Stream<OwnerUser?> get authStateChanges => _controller.stream;

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw const AuthException('Email atau password salah.');
    }
    _user = OwnerUser(id: 'u-1', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception('Network error');
    }
    _user = OwnerUser(id: 'u-2', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  group('AuthProvider', () {
    test('register, login, dan logout berhasil (US03-AC1, US03-AC2)', () async {
      final provider = AuthProvider(repository: _FakeAuthRepository());

      final signedUp = await provider.signUp(
        email: 'pemilikA@contoh.com',
        password: 'password123',
      );
      expect(signedUp, isTrue);
      expect(provider.isLoggedIn, isTrue);
      expect(provider.currentUser?.email, 'pemilikA@contoh.com');

      await provider.signOut();
      expect(provider.isLoggedIn, isFalse);
      expect(provider.currentUser, isNull);

      final signedIn = await provider.signIn(
        email: 'pemilikA@contoh.com',
        password: 'password123',
      );
      expect(signedIn, isTrue);
      expect(provider.isLoggedIn, isTrue);
    });

    test('menolak email tidak valid atau password kurang dari 6 karakter', () async {
      final provider = AuthProvider(repository: _FakeAuthRepository());

      final ok = await provider.signIn(email: 'bukan-email', password: '123');
      expect(ok, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoggedIn, isFalse);
    });

    test('menampilkan pesan error saat login gagal (US03-AC3)', () async {
      final provider = AuthProvider(
        repository: _FakeAuthRepository(shouldFail: true),
      );

      final ok = await provider.signIn(
        email: 'pemilik@contoh.com',
        password: 'password123',
      );
      expect(ok, isFalse);
      expect(provider.errorMessage, 'Email atau password salah.');
      expect(provider.isLoggedIn, isFalse);
    });
  });
}
