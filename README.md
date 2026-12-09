# KosFinder

Aplikasi mobile pencari dan pengelola kos menggunakan Flutter dan Supabase (Worksheet 11b).

## Fitur Utama (v0.1.0)
- **Pencari Kos (tanpa login)**: melihat daftar kos, membuka detail kos, mencari nama/area (*case-insensitive*), memfilter harga maksimal & fasilitas, serta melihat status ketersediaan kamar.
- **Pemilik Kos (login)**: mendaftar, login, logout, menambah kos baru, mengubah dan menghapus kos milik sendiri, serta memperbarui jumlah kamar tersedia.
- **Keamanan**: otorisasi ditegakkan di backend melalui Row Level Security (RLS) Supabase.

## Batasan Versi 1
Belum mencakup pembayaran online, chat, ulasan/rating, rekomendasi AI, verifikasi KTP, upload foto, dan peta interaktif.

## Cara Menjalankan
Siapkan proyek Supabase yang sudah menjalankan migrasi `supabase/migrations/001_init.sql`, lalu jalankan dengan menyuntikkan URL dan anon key via `--dart-define` (ganti nilai contoh di bawah dengan nilai asli proyek Supabase Anda):

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh_anon_key_anda
```

Atau di Android / emulator:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh_anon_key_anda
```

> **Catatan keamanan**: Jangan pernah menyimpan URL asli atau key ke dalam kode atau repository Git.
