import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../models/kos_filter.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos, filter, serta operasi CRUD pemilik.
class KosListProvider extends ChangeNotifier {
  KosListProvider({this.repository, KosWriteRepository? writeRepository})
      : _writeRepository = writeRepository ??
            (repository is KosWriteRepository ? repository as KosWriteRepository : null);

  final KosRepository? repository;
  final KosWriteRepository? _writeRepository;

  List<Kos> _allKos = const [];
  KosFilter _filter = const KosFilter();
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _mutationError;

  List<Kos> get allItems => List.unmodifiable(_allKos);
  List<Kos> get items => List.unmodifiable(_filter.apply(_allKos));
  KosFilter get filter => _filter;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get mutationError => _mutationError;
  bool get isConfigured => repository != null;

  /// Memvalidasi payload tambah/ubah kos sebelum dikirim ke Supabase.
  String? validateInput(KosPayload input) {
    if (input.name.trim().isEmpty) {
      return 'Nama kos wajib diisi.';
    }
    if (input.area.trim().isEmpty) {
      return 'Area atau lokasi kos wajib diisi.';
    }
    if (!kKosTypes.contains(input.kosType)) {
      return 'Tipe kos harus Putra, Putri, atau Campur.';
    }
    if (input.price <= 0) {
      return 'Harga sewa per bulan harus lebih dari 0.';
    }
    if (input.availableRooms < 0) {
      return 'Jumlah kamar tersedia tidak boleh negatif.';
    }
    if (input.contactPhone.trim().isEmpty) {
      return 'Nomor kontak pemilik wajib diisi.';
    }
    return null;
  }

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

  /// Menambahkan kos baru milik pemilik yang sedang login.
  Future<bool> addKos(KosPayload input, {required String ownerId}) async {
    final writeRepo = _writeRepository;
    if (writeRepo == null) {
      _mutationError = 'Layanan tulis Supabase belum terkonfigurasi.';
      notifyListeners();
      return false;
    }

    final validation = validateInput(input);
    if (validation != null) {
      _mutationError = validation;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _mutationError = null;
    notifyListeners();

    try {
      final created = await writeRepo.createKos(input, ownerId: ownerId);
      _allKos = [created, ..._allKos];
      return true;
    } catch (e) {
      _mutationError = _formatMutationError(
        e,
        fallback: 'Gagal menambah kos. Periksa koneksi internet Anda.',
      );
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Mengubah data kos milik pemilik yang sedang login.
  Future<bool> editKos(String id, KosPayload input) async {
    final writeRepo = _writeRepository;
    if (writeRepo == null) {
      _mutationError = 'Layanan tulis Supabase belum terkonfigurasi.';
      notifyListeners();
      return false;
    }

    final validation = validateInput(input);
    if (validation != null) {
      _mutationError = validation;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _mutationError = null;
    notifyListeners();

    try {
      final updated = await writeRepo.updateKos(id, input);
      _allKos = _allKos.map((item) => item.id == id ? updated : item).toList();
      return true;
    } catch (e) {
      _mutationError = _formatMutationError(
        e,
        fallback: 'Gagal mengubah kos. Pastikan Anda adalah pemilik kos ini.',
      );
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Menghapus kos milik pemilik yang sedang login.
  Future<bool> removeKos(String id) async {
    final writeRepo = _writeRepository;
    if (writeRepo == null) {
      _mutationError = 'Layanan tulis Supabase belum terkonfigurasi.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _mutationError = null;
    notifyListeners();

    try {
      await writeRepo.deleteKos(id);
      _allKos = _allKos.where((item) => item.id != id).toList();
      return true;
    } catch (e) {
      _mutationError = _formatMutationError(
        e,
        fallback: 'Gagal menghapus kos. Pastikan Anda adalah pemilik kos ini.',
      );
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String _formatMutationError(Object error, {required String fallback}) {
    if (error is StateError) {
      return error.message;
    }
    return fallback;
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
