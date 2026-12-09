import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _StubKosRepository implements KosRepository {
  _StubKosRepository({this.items = const [], this.shouldThrow = false});

  final List<Kos> items;
  final bool shouldThrow;

  @override
  Future<List<Kos>> fetchAll() async {
    if (shouldThrow) throw Exception('Offline');
    return items;
  }
}

void main() {
  testWidgets('menampilkan daftar kos dan halaman About NIM-Nama', (
    tester,
  ) async {
    final provider = KosListProvider(
      repository: _StubKosRepository(
        items: const [
          Kos(
            id: '1',
            ownerId: 'o1',
            name: 'Kos Harmoni',
            area: 'Singaraja',
            kosType: 'Campur',
            price: 900000,
            availableRooms: 4,
            facilities: ['WiFi'],
            description: 'Dekat kampus',
            contactPhone: '0811111111',
          ),
        ],
      ),
    );

    await tester.pumpWidget(KosFinderApp(kosListProvider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Kos Harmoni'), findsOneWidget);
    expect(find.text('Rp900.000 / bulan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(
      find.text('2415051050 - I Ketut Alit Junaedi Wardana'),
      findsOneWidget,
    );
  });

  testWidgets('menampilkan tombol Coba Lagi saat gagal koneksi (US01-AC4)', (
    tester,
  ) async {
    final provider = KosListProvider(
      repository: _StubKosRepository(shouldThrow: true),
    );

    await tester.pumpWidget(KosFinderApp(kosListProvider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
