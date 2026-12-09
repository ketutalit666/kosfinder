import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi koneksi Supabase dari `--dart-define` tanpa menulis key di kode.
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.anonKey,
  });

  /// Membaca konfigurasi dari compile-time `--dart-define`.
  factory SupabaseConfig.fromEnvironment() {
    return const SupabaseConfig(
      url: String.fromEnvironment('SUPABASE_URL'),
      anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  final String url;
  final String anonKey;

  /// Mengembalikan true jika URL dan anon key terisi valid.
  bool get isConfigured => validationError == null;

  /// Mengembalikan pesan error jika konfigurasi belum lengkap/valid, atau null.
  String? get validationError {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return 'Konfigurasi Supabase belum diisi. Jalankan aplikasi dengan '
          '--dart-define=SUPABASE_URL=... dan --dart-define=SUPABASE_ANON_KEY=...';
    }
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Format SUPABASE_URL tidak valid.';
    }
    return null;
  }

  /// Menginisialisasi Supabase bila `--dart-define` tersedia.
  static Future<bool> initializeFromEnvironment() async {
    final config = SupabaseConfig.fromEnvironment();
    if (!config.isConfigured) {
      return false;
    }
    await Supabase.initialize(
      url: config.url.trim(),
      publishableKey: config.anonKey.trim(),
    );
    return true;
  }
}
