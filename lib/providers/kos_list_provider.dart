import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../models/kos_filter.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos, pencarian, dan filter untuk layar pencari dan pemilik.
class KosListProvider extends ChangeNotifier {
  KosListProvider({this.repository});

  final KosRepository? repository;

  List<Kos> _allKos = const [];
  KosFilter _filter = const KosFilter();
  bool _isLoading = false;
  String? _errorMessage;

  List<Kos> get allItems => List.unmodifiable(_allKos);
  List<Kos> get items => List.unmodifiable(_filter.apply(_allKos));
  KosFilter get filter => _filter;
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

  /// Memperbarui kata kunci pencarian nama/area.
  void updateQuery(String query) {
    _filter = _filter.copyWith(query: query);
    notifyListeners();
  }

  /// Memperbarui batas harga maksimal (null untuk menghapus batas).
  void updateMaxPrice(int? maxPrice) {
    if (maxPrice == null || maxPrice <= 0) {
      _filter = _filter.copyWith(clearMaxPrice: true);
    } else {
      _filter = _filter.copyWith(maxPrice: maxPrice);
    }
    notifyListeners();
  }

  /// Menambah atau menghapus fasilitas dari filter aktif.
  void toggleFacility(String facility) {
    final next = Set<String>.from(_filter.selectedFacilities);
    if (!next.add(facility)) {
      next.remove(facility);
    }
    _filter = _filter.copyWith(selectedFacilities: next);
    notifyListeners();
  }

  /// Mengembalikan seluruh pencarian dan filter ke kondisi awal.
  void resetFilters() {
    _filter = const KosFilter();
    notifyListeners();
  }
}
