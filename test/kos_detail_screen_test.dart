import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_list_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _DetailStubRepository implements KosRepository {
  _DetailStubRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> fetchAll() async => items;
}

void main() {
  testWidgets('mengetuk kos membuka detail lengkap (US01-AC2)', (
    tester,
  ) async {
    final provider = KosListProvider(
      repository: _DetailStubRepository(const [
        Kos(
          id: 'k1',
          ownerId: 'o1',
          name: 'Kos Anggrek',
          area: 'Singaraja',
          kosType: 'Putri',
          price: 900000,
          availableRooms: 2,
          facilities: ['WiFi', 'AC'],
          description: 'Tenang dan dekat kampus Undiksha.',
          contactPhone: '081234567890',
        ),
      ]),
    );

    await tester.pumpWidget(KosFinderApp(kosListProvider: provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kos Anggrek'));
    await tester.pumpAndSettle();

    expect(find.text('Tenang dan dekat kampus Undiksha.'), findsOneWidget);
    expect(find.text('WiFi'), findsOneWidget);
    expect(find.text('AC'), findsOneWidget);
    expect(find.text('081234567890'), findsOneWidget);
    expect(find.text('Tersedia 2 kamar'), findsOneWidget);
  });
}
