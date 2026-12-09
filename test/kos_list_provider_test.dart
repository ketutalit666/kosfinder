import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository({this.result = const [], this.shouldThrow = false});

  final List<Kos> result;
  final bool shouldThrow;

  @override
  Future<List<Kos>> fetchAll() async {
    if (shouldThrow) {
      throw Exception('Network error');
    }
    return result;
  }
}

void main() {
  group('KosListProvider', () {
    test('memuat daftar kos dengan sukses (US01-AC1)', () async {
      final repo = _FakeKosRepository(
        result: const [
          Kos(
            id: '1',
            ownerId: 'o1',
            name: 'Kos Melati',
            area: 'Singaraja',
            kosType: 'Putri',
            price: 900000,
            availableRooms: 2,
            facilities: ['WiFi'],
            description: 'Nyaman',
            contactPhone: '08123456789',
          ),
        ],
      );
      final provider = KosListProvider(repository: repo);

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.items, hasLength(1));
      expect(provider.items.first.name, 'Kos Melati');
    });

    test('menangani daftar kosong tanpa error (US01-AC3)', () async {
      final provider = KosListProvider(repository: _FakeKosRepository());

      await provider.loadKos();

      expect(provider.errorMessage, isNull);
      expect(provider.items, isEmpty);
    });

    test('menampilkan pesan ramah saat koneksi gagal (US01-AC4)', () async {
      final provider = KosListProvider(
        repository: _FakeKosRepository(shouldThrow: true),
      );

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.items, isEmpty);
    });
  });
}
