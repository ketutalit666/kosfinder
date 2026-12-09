import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/config/supabase_config.dart';

void main() {
  group('SupabaseConfig', () {
    test('tidak terkonfigurasi jika url atau anonKey kosong', () {
      const config = SupabaseConfig(url: '', anonKey: '');
      expect(config.isConfigured, isFalse);
      expect(config.validationError, isNotNull);
    });

    test('tidak terkonfigurasi jika format url tidak valid', () {
      const config = SupabaseConfig(
        url: 'bukan-url',
        anonKey: 'contoh_anon_key',
      );
      expect(config.isConfigured, isFalse);
      expect(config.validationError, contains('SUPABASE_URL'));
    });

    test('valid jika url dan anonKey terisi benar', () {
      const config = SupabaseConfig(
        url: 'https://contoh-proyek.supabase.co',
        anonKey: 'contoh_anon_key',
      );
      expect(config.isConfigured, isTrue);
      expect(config.validationError, isNull);
    });
  });
}
