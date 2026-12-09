import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FilterFakeRepository implements KosRepository {
  _FilterFakeRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> fetchAll() async => items;
}

void main() {
  final sampleKos = [
    const Kos(
      id: '1',
      ownerId: 'o1',
      name: 'Kos Melati',
      area: 'Singaraja',
      kosType: 'Putri',
      price: 900000,
      availableRooms: 3,
      facilities: ['WiFi', 'Parkir'],
      description: 'Dekat kampus',
      contactPhone: '0811111111',
    ),
    const Kos(
      id: '2',
      ownerId: 'o2',
      name: 'Kos Eksklusif Bali',
      area: 'Singaraja',
      kosType: 'Campur',
      price: 2500000,
      availableRooms: 2,
      facilities: ['WiFi', 'AC', 'KM Dalam'],
      description: 'Lengkap',
      contactPhone: '0822222222',
    ),
    const Kos(
      id: '3',
      ownerId: 'o1',
      name: 'Kos Denpasar',
      area: 'Renon',
      kosType: 'Putra',
      price: 1500000,
      availableRooms: 1,
      facilities: ['WiFi', 'AC'],
      description: 'Pusat kota',
      contactPhone: '0833333333',
    ),
  ];

  group('KosFilter dan KosListProvider filter', () {
    test('pencarian singaraja dan Singaraja memberi hasil sama (US02-AC1)', () async {
      final provider = KosListProvider(
        repository: _FilterFakeRepository(sampleKos),
      );
      await provider.loadKos();

      provider.updateQuery('singaraja');
      final lowerResults = provider.items.map((e) => e.id).toList();

      provider.updateQuery('Singaraja');
      final titleResults = provider.items.map((e) => e.id).toList();

      expect(lowerResults, ['1', '2']);
      expect(titleResults, lowerResults);
    });

    test('filter harga maksimal Rp2.000.000 dan fasilitas (US02-AC2)', () async {
      final provider = KosListProvider(
        repository: _FilterFakeRepository(sampleKos),
      );
      await provider.loadKos();

      provider.updateMaxPrice(2000000);
      expect(provider.items.map((e) => e.id).toList(), ['1', '3']);

      provider.toggleFacility('AC');
      expect(provider.items.map((e) => e.id).toList(), ['3']);

      provider.resetFilters();
      expect(provider.items, hasLength(3));
    });

    test('hasil kosong ketika tidak ada kos cocok (US02-AC3)', () async {
      final provider = KosListProvider(
        repository: _FilterFakeRepository(sampleKos),
      );
      await provider.loadKos();

      provider.updateQuery('Ubud');
      expect(provider.items, isEmpty);
      expect(provider.filter.isActive, isTrue);
    });
  });
}
