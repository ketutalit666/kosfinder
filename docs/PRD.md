# PRD: KosFinder (v0.1.0)

## 1. Masalah dan Tujuan Terukur
- **Masalah**: Informasi kos di sekitar kampus tersebar di media sosial, grup WhatsApp, dan mulut ke mulut. Pencari kos sulit membandingkan harga, lokasi, fasilitas, dan status kamar; pemilik sulit memperbarui data kosnya di satu tempat.
- **Tujuan Terukur**:
  1. Pencari dapat menemukan, menyaring, dan membuka detail kos dari database nyata tanpa login dalam <= 3 langkah.
  2. Pemilik terautentikasi dapat menambah, mengubah, memperbarui kamar, dan menghapus kos miliknya sendiri, sementara akses pemilik lain ditolak 100% di backend.
  3. Seluruh Acceptance Criteria (AC) dasar dan skenario negatif lulus uji pada build rilis v0.1.0.

## 2. Pengguna
- **Pencari Kos**: Mahasiswa atau masyarakat umum (tanpa login).
- **Pemilik Kos**: Pemilik atau pengelola kos (wajib login dengan email & password).

## 3. Scope Versi 1
**Masuk Scope**:
- Daftar kos & detail kos (nama, area, tipe `Putra`/`Putri`/`Campur`, harga bulanan angka, fasilitas, deskripsi, nomor kontak, jumlah kamar tersedia).
- Pencarian teks (nama/area, *case-insensitive*), filter harga maksimal, filter fasilitas, dan reset filter.
- Registrasi, login, dan logout pemilik kos (Supabase Auth).
- Tambah, ubah, hapus kos milik sendiri beserta pembaruan jumlah kamar tersedia (status `"Penuh"` bila `0`).
- Halaman About menampilkan `2415051050 - I Ketut Alit Junaedi Wardana`.

**TIDAK Masuk Scope**:
- Pembayaran online / booking, chat, ulasan dan rating, rekomendasi AI, verifikasi KTP, upload foto ke storage, peta interaktif / GPS.

## 4. Non-Functional Requirements (NFR)
- **Keamanan**: Hak akses tulis (tambah/ubah/hapus) ditegakkan di backend melalui Row Level Security (RLS) Supabase, bukan hanya menyembunyikan tombol di UI. Kunci rahasia (`service_role`) dan kredensial tidak pernah ada di kode atau repository; `SUPABASE_URL` & `SUPABASE_ANON_KEY` disuntikkan via `--dart-define`.
- **Keandalan**: Kondisi offline, timeout, atau data kosong ditangani dengan pesan informatif dan tombol coba lagi tanpa crash.
- **Kemudahan Pakai**: Label Bahasa Indonesia yang jelas, validasi form langsung pada field, dan konfirmasi sebelum hapus data.
- **Performa**: Daftar kos tampil <= 3 detik pada koneksi normal; filter dan pencarian berjalan responsif tanpa membekukan UI.
- **Privasi**: Email/password pemilik hanya dikelola oleh Supabase Auth; nomor kontak kos hanya yang sengaja dipublikasikan pemilik pada data kos.

## 5. User Story & 6. Acceptance Criteria

### US01 — Melihat Daftar dan Detail Kos
*Sebagai pencari kos, saya ingin melihat daftar kos dan membuka detailnya tanpa perlu login, agar saya bisa membandingkan pilihan kos dengan cepat.*
- **US01-AC1**: **Given** aplikasi dibuka tanpa login dan koneksi aktif, **When** halaman utama dimuat, **Then** daftar kos dari Supabase tampil berisi nama, area, tipe, harga bulanan, dan status kamar.
- **US01-AC2**: **Given** daftar kos tampil, **When** pencari mengetuk salah satu kos, **Then** halaman detail menampilkan deskripsi, daftar fasilitas, tipe, kontak pemilik, dan ketersediaan kamar.
- **US01-AC3**: **Given** belum ada data kos di database, **When** halaman utama dimuat, **Then** tampil pesan data kosong yang ramah tanpa crash.
- **US01-AC4**: **Given** perangkat offline / server gagal diakses, **When** memuat daftar kos, **Then** tampil pesan gagal terhubung dan tombol "Coba Lagi" tanpa crash.

### US02 — Mencari dan Memfilter Kos
*Sebagai pencari kos, saya ingin mencari berdasarkan nama/area serta menyaring harga maksimal dan fasilitas, agar saya cepat menemukan kos yang sesuai kebutuhan.*
- **US02-AC1**: **Given** daftar kos berisi kos di area "Singaraja", **When** pencari mengetik `"singaraja"` atau `"Singaraja"`, **Then** keduanya menampilkan hasil kos yang sama (*case-insensitive*).
- **US02-AC2**: **Given** terdapat kos seharga Rp900.000 dan Rp2.500.000, **When** filter harga maksimal Rp2.000.000 (dan/atau fasilitas tertentu) diterapkan, **Then** hanya kos Rp900.000 yang memenuhi seluruh kriteria yang tampil, dan tombol reset mengembalikan daftar penuh.
- **US02-AC3**: **Given** tidak ada kos yang cocok dengan kata kunci atau filter, **When** pencarian/filter aktif, **Then** tampil pesan hasil kosong beserta tombol reset filter.

### US03 — Autentikasi Pemilik Kos
*Sebagai pemilik kos, saya ingin mendaftar, login, dan logout, agar hanya pemilik terautentikasi yang dapat mengelola kosnya.*
- **US03-AC1**: **Given** pengguna berada di halaman akun pemilik, **When** mendaftar dengan email valid dan password >= 6 karakter, **Then** akun dibuat di Supabase Auth dan sesi pemilik aktif.
- **US03-AC2**: **Given** pemilik telah login, **When** menekan tombol Logout, **Then** sesi berakhir dan aplikasi kembali ke mode pencari tanpa mengganggu akses lihat daftar kos.
- **US03-AC3**: **Given** input login/daftar salah atau koneksi terputus, **When** mengirim form, **Then** tampil pesan error yang jelas dan sesi tidak berubah.

### US04 — Mengelola Kos Milik Sendiri
*Sebagai pemilik kos, saya ingin menambah, mengubah, dan menghapus kos milik saya sendiri, agar informasi kos saya selalu akurat dan aman dari perubahan pihak lain.*
- **US04-AC1**: **Given** pemilik A sudah login, **When** mengisi form tambah kos dengan data valid (nama, area, harga > 0, tipe, kontak), **Then** kos baru tersimpan ke Supabase dengan `owner_id` milik A dan tampil di daftar.
- **US04-AC2**: **Given** pemilik A membuka kos miliknya, **When** mengubah data atau menghapus lalu menyetujui dialog konfirmasi, **Then** perubahan atau penghapusan tersimpan di Supabase.
- **US04-AC3**: **Given** pemilik B login dan melihat kos milik pemilik A, **When** membuka detail kos A atau mencoba memodifikasi/menghapus lewat API/Supabase, **Then** tombol edit/hapus tidak tersedia di UI dan permintaan ke backend ditolak oleh policy RLS.
- **US04-AC4**: **Given** form berisi field wajib kosong atau harga <= 0 atau koneksi gagal, **When** pemilik menyimpan data, **Then** penyimpanan ditolak dengan pesan validasi/error yang jelas.

### US05 — Ketersediaan Kamar (Bonus)
*Sebagai pemilik kos dan pencari kos, saya ingin status jumlah kamar tersedia selalu diperbarui dan terlihat jelas, agar pencari tahu kos masih tersedia atau penuh.*
- **US05-AC1**: **Given** pemilik A mengubah `available_rooms` kos miliknya menjadi `0` atau angka positif, **When** disimpan, **Then** nilai terbaru langsung terlihat di detail dan daftar kos sisi pencari.
- **US05-AC2**: **Given** `available_rooms == 0`, **When** pencari melihat kartu atau detail kos, **Then** tampil label `"Penuh"`; jika `> 0`, tampil jumlah kamar tersedia.

## 7. Keputusan Klarifikasi
1. **Konfirmasi email Supabase Auth**: Dimatikan sementara selama praktikum agar pemilik A & B bisa langsung login setelah registrasi.
2. **Fasilitas standar**: Menggunakan daftar tetap `WiFi`, `AC`, `KM Dalam`, `Parkir`, `Kasur`, `Dapur`.
