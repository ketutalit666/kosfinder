import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _CrudFakeRepository implements KosRepository, KosWriteRepository {
  final List<Kos> _store = [];
  bool rejectOwnership = false;

  @override
  Future<List<Kos>> fetchAll() async => List.of(_store);

  @override
  Future<Kos> createKos(KosPayload input, {required String ownerId}) async {
    final created = Kos(
      id: 'k-${_store.length + 1}',
      ownerId: ownerId,
      name: input.name,
      area: input.area,
      kosType: input.kosType,
      price: input.price,
      availableRooms: input.availableRooms,
      facilities: input.facilities,
      description: input.description,
      contactPhone: input.contactPhone,
    );
    _store.insert(0, created);
    return created;
  }

  @override
  Future<Kos> updateKos(String id, KosPayload input) async {
    if (rejectOwnership) {
      throw StateError('Akses ditolak: bukan pemilik kos.');
    }
    final index = _store.indexWhere((k) => k.id == id);
    final old = _store[index];
    final updated = Kos(
      id: old.id,
      ownerId: old.ownerId,
      name: input.name,
      area: input.area,
      kosType: input.kosType,
      price: input.price,
      availableRooms: input.availableRooms,
      facilities: input.facilities,
      description: input.description,
      contactPhone: input.contactPhone,
    );
    _store[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteKos(String id) async {
    if (rejectOwnership) {
      throw StateError('Akses ditolak: bukan pemilik kos.');
    }
    _store.removeWhere((k) => k.id == id);
  }
}

void main() {
  const validPayload = KosPayload(
    name: 'Kos Nusa',
    area: 'Singaraja',
    kosType: 'Putra',
    price: 1000000,
    availableRooms: 2,
    facilities: ['WiFi'],
    description: 'Dekat kampus',
    contactPhone: '08123456789',
  );

  group('KosListProvider CRUD dan validasi', () {
    test('menolak input tidak valid seperti nama kosong atau harga <= 0 (US04-AC4)', () async {
      final repo = _CrudFakeRepository();
      final provider = KosListProvider(repository: repo);

      final emptyName = await provider.addKos(
        const KosPayload(
          name: ' ',
          area: 'Singaraja',
          kosType: 'Putra',
          price: 1000000,
          availableRooms: 1,
          facilities: [],
          description: '',
          contactPhone: '0812',
        ),
        ownerId: 'owner-A',
      );
      expect(emptyName, isFalse);
      expect(provider.mutationError, contains('Nama kos'));

      final badPrice = await provider.addKos(
        const KosPayload(
          name: 'Kos A',
          area: 'Singaraja',
          kosType: 'Putra',
          price: 0,
          availableRooms: 1,
          facilities: [],
          description: '',
          contactPhone: '0812',
        ),
        ownerId: 'owner-A',
      );
      expect(badPrice, isFalse);
      expect(provider.mutationError, contains('Harga'));
    });

    test('pemilik A dapat tambah, ubah, dan hapus kos miliknya (US04-AC1, US04-AC2)', () async {
      final repo = _CrudFakeRepository();
      final provider = KosListProvider(repository: repo);

      final added = await provider.addKos(validPayload, ownerId: 'owner-A');
      expect(added, isTrue);
      expect(provider.items, hasLength(1));

      final id = provider.items.first.id;
      final edited = await provider.editKos(
        id,
        const KosPayload(
          name: 'Kos Nusa Baru',
          area: 'Singaraja',
          kosType: 'Putra',
          price: 1200000,
          availableRooms: 0,
          facilities: ['WiFi', 'AC'],
          description: 'Renovasi baru',
          contactPhone: '08123456789',
        ),
      );
      expect(edited, isTrue);
      expect(provider.items.first.name, 'Kos Nusa Baru');
      expect(provider.items.first.price, 1200000);

      final removed = await provider.removeKos(id);
      expect(removed, isTrue);
      expect(provider.items, isEmpty);
    });

    test('pemilik B ditolak saat mencoba mengubah atau menghapus kos A (US04-AC3)', () async {
      final repo = _CrudFakeRepository();
      final provider = KosListProvider(repository: repo);

      await provider.addKos(validPayload, ownerId: 'owner-A');
      final id = provider.items.first.id;

      repo.rejectOwnership = true;
      final edited = await provider.editKos(id, validPayload);
      expect(edited, isFalse);
      expect(provider.mutationError, contains('Akses ditolak'));

      final removed = await provider.removeKos(id);
      expect(removed, isFalse);
      expect(provider.mutationError, contains('Akses ditolak'));
      expect(provider.items, hasLength(1));
    });
  });
}
