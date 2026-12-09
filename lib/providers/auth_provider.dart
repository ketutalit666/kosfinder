import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/auth_repository.dart';

/// Mengelola status autentikasi pemilik kos (register, login, logout).
class AuthProvider extends ChangeNotifier {
  AuthProvider({this.repository}) {
    final repo = repository;
    if (repo != null) {
      _currentUser = repo.currentUser;
      _authSub = repo.authStateChanges.listen((user) {
        _currentUser = user;
        notifyListeners();
      });
    }
  }

  final AuthRepository? repository;
  StreamSubscription<OwnerUser?>? _authSub;

  OwnerUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  OwnerUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConfigured => repository != null;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  String? _validateCredentials(String email, String password) {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    return null;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      email: email,
      password: password,
      action: (repo) => repo.signIn(email: email, password: password),
      fallbackError: 'Gagal login. Periksa email, password, atau koneksi internet Anda.',
    );
  }

  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      email: email,
      password: password,
      action: (repo) => repo.signUp(email: email, password: password),
      fallbackError: 'Gagal mendaftar. Periksa koneksi internet Anda.',
    );
  }

  Future<bool> _runAuthAction({
    required String email,
    required String password,
    required Future<OwnerUser> Function(AuthRepository repo) action,
    required String fallbackError,
  }) async {
    final repo = repository;
    if (repo == null) {
      _errorMessage = 'Supabase belum dikonfigurasi.';
      notifyListeners();
      return false;
    }

    final validation = _validateCredentials(email, password);
    if (validation != null) {
      _errorMessage = validation;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await action(repo);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = fallbackError;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    final repo = repository;
    if (repo == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repo.signOut();
      _currentUser = null;
    } catch (_) {
      _errorMessage = 'Gagal logout. Periksa koneksi internet Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
