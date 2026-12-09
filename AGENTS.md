# AGENTS.md — Aturan Kerja Agen AI KosFinder

## 1. Konteks Proyek & Dokumen Acuan
Proyek **KosFinder** adalah aplikasi mobile pencari dan pengelola kos berbasis Flutter dengan backend Supabase.
Dokumen acuan utama (baca hanya berkas yang relevan dengan task):
- `docs/PRD.md`: User story (`US01`–`US05`), Acceptance Criteria (`AC`), scope versi 1, dan NFR.
- `docs/ARCHITECTURE.md`: Struktur layer, skema database, RLS, konfigurasi, dan rilis.
- `docs/TASKS.md`: Daftar task kecil (`T01`, `T02`, ...) per vertical slice dan daftar file yang boleh diubah.

## 2. Cara Kerja
- **Satu task per permintaan**: Kerjakan hanya satu task yang diminta SE, jangan mengerjakan task lain sekaligus.
- **Batas perubahan file**: Jangan mengubah atau membuat file di luar daftar file yang tercantum pada task tersebut.
- **Rencanakan dulu**: Untuk perubahan besar atau lintas banyak komponen, buat rencana singkat dan minta persetujuan SE dulu.
- **Solusi paling sederhana**: Hindari over-engineering (tanpa microservice, cache lokal tambahan, atau library state management ganda).
- **Larangan menambah package**: Jangan menambahkan package baru di `pubspec.yaml` tanpa persetujuan eksplisit dari SE.

## 3. Teknologi
- **Frontend**: Flutter (Dart) dengan state management `provider`.
- **Backend**: Supabase (`supabase_flutter`) untuk database PostgreSQL, Auth, dan Row Level Security (RLS).

## 4. Aturan Keamanan
- **Tidak ada secret di kode/chat/repo**: Jangan pernah menuliskan URL asli, `anon key`, `service_role key`, password, atau file `.env` ke dalam kode atau Git.
- **`service_role` dilarang di aplikasi**: Aplikasi client hanya memakai `SUPABASE_URL` dan `SUPABASE_ANON_KEY` lewat `--dart-define`.
- **Otorisasi di backend**: Hak akses baca/tulis wajib ditegakkan melalui policy **Row Level Security (RLS)** di Supabase, bukan hanya menyembunyikan tombol di UI.

## 5. Aturan Git & Commit
- Satu task atau satu dokumen = satu commit.
- Pesan commit wajib menyebut ID task atau jenis dokumen (contoh: `T03: daftar kos (US01-AC1)` atau `docs: tambah PRD`).
- Commit dan push hanya dilakukan setelah mendapat persetujuan SE.

## 6. Definition of Done (DoD)
Sebuah task dinyatakan selesai apabila:
1. `flutter analyze` bersih (0 error / 0 warning baru).
2. `flutter test` seluruh unit/widget test lulus.
3. Aplikasi dapat dijalankan dan diverifikasi di device target (Chrome / Android).
4. Agen melaporkan ringkas: apa yang berubah, hasil `analyze` dan `test`, cara mencoba di aplikasi, dan apa yang belum diuji.

## 7. Identitas Pembuat (Halaman About)
Halaman About pada aplikasi wajib menampilkan identitas SE:
`2415051050 - I Ketut Alit Junaedi Wardana`
