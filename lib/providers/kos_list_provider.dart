import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos untuk layar pencari dan pemilik.
class KosListProvider extends ChangeNotifier {
  KosListProvider({this.repository});

  final KosRepository? repository;

  List<Kos> _allKos = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Kos> get items => List.unmodifiable(_allKos);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConfigured => repository != null;

  /// Memuat seluruh data kos dari repository.
  Future<void> loadKos() async {
    final repo = repository;
    if (repo == null) {
      _errorMessage = null;
      _allKos = const [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allKos = await repo.fetchAll();
    } catch (_) {
      _errorMessage =
          'Gagal memuat daftar kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
