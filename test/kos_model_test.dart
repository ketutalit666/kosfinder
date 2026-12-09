import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/utils/price_formatter.dart';

void main() {
  group('Kos model', () {
    test('memetakan JSON Supabase dengan benar', () {
      final kos = Kos.fromJson({
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'name': 'Kos Melati',
        'area': 'Singaraja',
        'kos_type': 'Putri',
        'price': 900000,
        'available_rooms': 3,
        'facilities': ['WiFi', 'KM Dalam'],
        'description': 'Dekat kampus',
        'contact_phone': '08123456789',
        'created_at': '2026-12-01T10:00:00Z',
      });

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.name, 'Kos Melati');
      expect(kos.area, 'Singaraja');
      expect(kos.price, 900000);
      expect(kos.facilities, ['WiFi', 'KM Dalam']);
      expect(kos.isFull, isFalse);
      expect(kos.availabilityLabel, 'Tersedia 3 kamar');
    });

    test('menampilkan status Penuh saat kamar 0', () {
      final kos = Kos.fromJson({
        'id': 'kos-2',
        'owner_id': 'owner-1',
        'name': 'Kos Mawar',
        'area': 'Banyuasri',
        'kos_type': 'Putra',
        'price': 1200000,
        'available_rooms': 0,
        'facilities': <String>[],
        'description': '',
        'contact_phone': '08123456780',
      });

      expect(kos.isFull, isTrue);
      expect(kos.availabilityLabel, 'Penuh');
    });
  });

  group('formatRupiah', () {
    test('memformat angka harga ke format Rupiah bertitik', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(900000), 'Rp900.000');
      expect(formatRupiah(2500000), 'Rp2.500.000');
    });
  });
}
