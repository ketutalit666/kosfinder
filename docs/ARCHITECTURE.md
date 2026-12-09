# Arsitektur KosFinder (`docs/ARCHITECTURE.md`)

## 1. Komponen Aplikasi (Screen - Provider - Repository - Supabase)
Aplikasi memakai arsitektur 4 lapis yang sederhana tanpa layer abstraksi berlebih:
1. **Screen (`lib/screens/`)**: Menampilkan UI, menangkap input pengguna, memanggil method pada `Provider`, dan merender state (`loading`, `data`, `empty`, `error`). *(US01–US05)*
2. **Provider (`lib/providers/`)**: `ChangeNotifier` yang menyimpan state UI, menjalankan validasi form/filter, dan memanggil `Repository`. *(US01–US05)*
3. **Repository (`lib/repositories/`)**: Abstraksi tipis yang berkomunikasi dengan `SupabaseClient` dan memetakan JSON ↔ model Dart (`Kos`, `KosFilter`). *(US01–US05)*
4. **Supabase (`lib/config/supabase_config.dart` + backend)**: Menyediakan Auth (`email/password`) dan tabel PostgreSQL `kos_listings` yang dilindungi RLS. *(US01–US05)*

## 2. Daftar Layar dan Alur Navigasi
- **`KosListScreen`** (halaman awal): Daftar kos, search bar (area/nama), filter harga maksimal & fasilitas, tombol reset, tombol menu ke *Akun Pemilik* dan *About*. *(US01, US02, US05)*
- **`KosDetailScreen`**: Detail lengkap kos (deskripsi, fasilitas, kontak, status kamar/`"Penuh"`). Jika pemilik yang login adalah pemilik kos (`kos.ownerId == currentUserId`), tampil tombol **Ubah** dan **Hapus** (dengan dialog konfirmasi). *(US01, US04, US05)*
- **`OwnerAuthScreen`**: Form Login & Daftar akun pemilik (email + password) atau info akun + tombol Logout jika sudah login, serta tombol **Tambah Kos**. *(US03, US04)*
- **`KosFormScreen`**: Form tambah/ubah data kos (nama, area, tipe, harga angka, fasilitas, kamar tersedia, kontak, deskripsi) dengan validasi input. *(US04, US05)*
- **`AboutScreen`**: Informasi singkat versi 1 dan identitas wajib `2415051050 - I Ketut Alit Junaedi Wardana`. *(Ketentuan AGENTS.md)*

## 3. Rencana Database & Aturan Akses (RLS)
Satu tabel utama `public.kos_listings` di Supabase (`supabase/migrations/001_init.sql`):
- `id` (`uuid`, primary key, default `gen_random_uuid()`)
- `owner_id` (`uuid`, not null, references `auth.users(id)` on delete cascade, default `auth.uid()`)
- `name` (`text`, not null)
- `area` (`text`, not null)
- `kos_type` (`text`, not null, check in `('Putra', 'Putri', 'Campur')`)
- `price` (`integer`, not null, check `price > 0`) — harga bulanan dalam Rupiah (angka)
- `available_rooms` (`integer`, not null, default `1`, check `available_rooms >= 0`)
- `facilities` (`text[]`, not null, default `'{}'`)
- `description` (`text`, not null, default `''`)
- `contact_phone` (`text`, not null)
- `created_at` (`timestamptz`, not null, default `now()`)
- `updated_at` (`timestamptz`, not null, default `now()`)

**Aturan Akses (Row Level Security)**:
- **SELECT (Lihat)**: Semua pengguna (termasuk anonim/pencari tanpa login) boleh membaca seluruh baris `kos_listings`. *(US01, US02)*
- **INSERT (Tambah)**: Hanya pengguna terautentikasi, dan `owner_id` wajib sama dengan `auth.uid()`. *(US04)*
- **UPDATE (Ubah)**: Hanya pengguna terautentikasi yang `auth.uid() = owner_id` (diperiksa di `USING` dan `WITH CHECK`). *(US04, US05)*
- **DELETE (Hapus)**: Hanya pengguna terautentikasi yang `auth.uid() = owner_id`. *(US04)*

## 4. Konfigurasi (Tanpa Hardcode Key)
`SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca saat compile/run melalui `--dart-define`:
```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
```
Jika salah satu kosong, aplikasi menampilkan pesan konfigurasi belum lengkap tanpa crash.

## 5. Cara Rilis
1. Pastikan `flutter analyze` bersih dan `flutter test` lulus.
2. Build APK: `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (atau debug build bila signing belum dikonfigurasi).
3. Buat tag Git `v0.1.0`, push ke GitHub, lalu unggah APK dari `build/app/outputs/flutter-apk/` ke **GitHub Releases** (file APK tidak di-commit ke Git).

## 6. Package yang Dibutuhkan
- `provider` *(US01–US05)*: State management sederhana sesuai `AGENTS.md`.
- `supabase_flutter` *(US01–US05)*: Klien resmi Supabase Auth & PostgREST.
- Tanpa package tambahan lain: format Rupiah dan logika filter memakai Dart standar.
