import 'kos.dart';

/// Kriteria pencarian dan penyaringan daftar kos.
class KosFilter {
  const KosFilter({
    this.query = '',
    this.maxPrice,
    this.selectedFacilities = const <String>{},
  });

  final String query;
  final int? maxPrice;
  final Set<String> selectedFacilities;

  bool get isActive =>
      query.trim().isNotEmpty ||
      (maxPrice != null && maxPrice! > 0) ||
      selectedFacilities.isNotEmpty;

  KosFilter copyWith({
    String? query,
    int? maxPrice,
    bool clearMaxPrice = false,
    Set<String>? selectedFacilities,
  }) {
    return KosFilter(
      query: query ?? this.query,
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      selectedFacilities: selectedFacilities ?? this.selectedFacilities,
    );
  }

  /// Menyaring daftar kos sesuai query (case-insensitive), harga maks, dan fasilitas.
  List<Kos> apply(List<Kos> source) {
    final normalizedQuery = query.trim().toLowerCase();
    final requiredFacilities =
        selectedFacilities.map((f) => f.toLowerCase()).toSet();

    return source.where((kos) {
      if (normalizedQuery.isNotEmpty) {
        final matchName = kos.name.toLowerCase().contains(normalizedQuery);
        final matchArea = kos.area.toLowerCase().contains(normalizedQuery);
        if (!matchName && !matchArea) {
          return false;
        }
      }

      if (maxPrice != null && maxPrice! > 0 && kos.price > maxPrice!) {
        return false;
      }

      if (requiredFacilities.isNotEmpty) {
        final kosFacilities =
            kos.facilities.map((f) => f.toLowerCase()).toSet();
        if (!kosFacilities.containsAll(requiredFacilities)) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
