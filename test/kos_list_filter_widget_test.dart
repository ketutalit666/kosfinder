import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FilterWidgetStubRepo implements KosRepository {
  _FilterWidgetStubRepo(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> fetchAll() async => items;
}

void main() {
  final sample = const [
    Kos(
      id: '1',
      ownerId: 'o1',
      name: 'Kos Melati',
      area: 'Singaraja',
      kosType: 'Putri',
      price: 900000,
      availableRooms: 2,
      facilities: ['WiFi', 'Parkir'],
      description: 'Nyaman',
      contactPhone: '0811111111',
    ),
    Kos(
      id: '2',
      ownerId: 'o2',
      name: 'Kos Grand',
      area: 'Singaraja',
      kosType: 'Campur',
      price: 2500000,
      availableRooms: 1,
      facilities: ['WiFi', 'AC'],
      description: 'Mewah',
      contactPhone: '0822222222',
    ),
  ];

  testWidgets('filter pencarian, harga maks, dan reset di UI (US02)', (
    tester,
  ) async {
    final provider = KosListProvider(
      repository: _FilterWidgetStubRepo(sample),
    );
    await tester.pumpWidget(KosFinderApp(kosListProvider: provider));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('search_kos_field')), 'singaraja');
    await tester.pumpAndSettle();
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Grand'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('max_price_field')), '2000000');
    await tester.pumpAndSettle();
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Grand'), findsNothing);

    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada kos yang sesuai'), findsOneWidget);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Grand'), findsOneWidget);
  });
}
