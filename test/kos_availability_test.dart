import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _AvailabilityKosRepo implements KosRepository, KosWriteRepository {
  _AvailabilityKosRepo(List<Kos> seed) : _items = List.of(seed);

  final List<Kos> _items;

  @override
  Future<List<Kos>> fetchAll() async => List.of(_items);

  @override
  Future<Kos> createKos(KosPayload input, {required String ownerId}) async {
    throw UnimplementedError();
  }

  @override
  Future<Kos> updateKos(String id, KosPayload input) async {
    final idx = _items.indexWhere((k) => k.id == id);
    final old = _items[idx];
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
    _items[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteKos(String id) async {}
}

class _OwnerAAuthRepo implements AuthRepository {
  final _controller = StreamController<OwnerUser?>.broadcast();
  OwnerUser? _user = const OwnerUser(id: 'owner-A', email: 'a@kos.com');

  @override
  OwnerUser? get currentUser => _user;

  @override
  Stream<OwnerUser?> get authStateChanges => _controller.stream;

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async =>
      _user!;

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async =>
      _user!;

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('pemilik ubah kamar ke 0 menampilkan Penuh di detail dan daftar (US05-AC1, US05-AC2)', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final kosRepo = _AvailabilityKosRepo(const [
      Kos(
        id: 'k-1',
        ownerId: 'owner-A',
        name: 'Kos Cempaka',
        area: 'Singaraja',
        kosType: 'Putri',
        price: 900000,
        availableRooms: 2,
        facilities: ['WiFi'],
        description: 'Nyaman',
        contactPhone: '08123456',
      ),
    ]);

    await tester.pumpWidget(
      KosFinderApp(
        kosListProvider: KosListProvider(repository: kosRepo),
        authProvider: AuthProvider(repository: _OwnerAAuthRepo()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tersedia 2 kamar'), findsOneWidget);

    await tester.tap(find.text('Kos Cempaka'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit_kos_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('kos_rooms_field')), '0');
    final submitFinder = find.byKey(const Key('kos_submit_button'));
    await tester.ensureVisible(submitFinder);
    await tester.pumpAndSettle();
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    expect(find.text('Penuh'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Penuh'), findsOneWidget);
  });
}
