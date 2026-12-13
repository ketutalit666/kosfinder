import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _InMemoryKosRepo implements KosRepository, KosWriteRepository {
  _InMemoryKosRepo(List<Kos> seed) : _items = List.of(seed);

  final List<Kos> _items;

  @override
  Future<List<Kos>> fetchAll() async => List.of(_items);

  @override
  Future<Kos> createKos(KosPayload input, {required String ownerId}) async {
    final created = Kos(
      id: 'k-${_items.length + 1}',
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
    _items.insert(0, created);
    return created;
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
  Future<void> deleteKos(String id) async {
    _items.removeWhere((k) => k.id == id);
  }
}

class _TwoOwnerAuthRepo implements AuthRepository {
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
    _user = OwnerUser(
      id: email.startsWith('pemilikA') ? 'owner-A' : 'owner-B',
      email: email,
    );
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) =>
      signIn(email: email, password: password);

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('pemilik A bisa tambah dan hapus kos, pemilik B tidak melihat tombol edit/hapus', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final kosRepo = _InMemoryKosRepo(const [
      Kos(
        id: 'k-a',
        ownerId: 'owner-A',
        name: 'Kos Milik A',
        area: 'Singaraja',
        kosType: 'Putri',
        price: 900000,
        availableRooms: 2,
        facilities: ['WiFi'],
        description: 'Kos A',
        contactPhone: '08111111',
      ),
    ]);
    final kosProvider = KosListProvider(repository: kosRepo);
    final authProvider = AuthProvider(repository: _TwoOwnerAuthRepo());

    await tester.pumpWidget(
      KosFinderApp(kosListProvider: kosProvider, authProvider: authProvider),
    );
    await tester.pumpAndSettle();

    // Login sebagai Pemilik B -> tidak boleh lihat tombol ubah/hapus pada Kos Milik A
    await tester.tap(find.byKey(const Key('owner_account_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'pemilikB@contoh.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kos Milik A'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit_kos_button')), findsNothing);
    expect(find.byKey(const Key('delete_kos_button')), findsNothing);

    // Kembali, logout B, login sebagai Pemilik A
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('owner_account_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'pemilikA@contoh.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    // Pemilik A tambah kos baru
    await tester.tap(find.byKey(const Key('add_kos_button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('kos_name_field')), 'Kos Baru A');
    await tester.enterText(find.byKey(const Key('kos_area_field')), 'Penarukan');
    await tester.enterText(find.byKey(const Key('kos_price_field')), '1100000');
    await tester.enterText(find.byKey(const Key('kos_contact_field')), '08999999');
    final submitFinder = find.byKey(const Key('kos_submit_button'));
    await tester.ensureVisible(submitFinder);
    await tester.pumpAndSettle();
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    final createdFinder = find.text('Kos Baru A');
    expect(createdFinder, findsOneWidget);

    // Pemilik A buka detail Kos Baru A dan hapus dengan konfirmasi
    await tester.ensureVisible(createdFinder);
    await tester.pumpAndSettle();
    await tester.tap(createdFinder);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit_kos_button')), findsOneWidget);
    expect(find.byKey(const Key('delete_kos_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete_kos_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete_button')));
    await tester.pumpAndSettle();

    expect(find.text('Kos Baru A'), findsNothing);
  });
}
