import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _StubKosRepo implements KosRepository {
  @override
  Future<List<Kos>> fetchAll() async => const [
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
          contactPhone: '0811111111',
        ),
      ];
}

class _StubAuthRepo implements AuthRepository {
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
    _user = OwnerUser(id: 'u1', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    _user = OwnerUser(id: 'u2', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('pencari tanpa login lihat daftar, pemilik bisa login dan logout', (
    tester,
  ) async {
    final kosProvider = KosListProvider(repository: _StubKosRepo());
    final authProvider = AuthProvider(repository: _StubAuthRepo());

    await tester.pumpWidget(
      KosFinderApp(kosListProvider: kosProvider, authProvider: authProvider),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);

    await tester.tap(find.byKey(const Key('owner_account_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'pemilikA@contoh.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'rahasia123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('pemilikA@contoh.com'), findsOneWidget);

    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth_email_field')), findsOneWidget);
  });
}
