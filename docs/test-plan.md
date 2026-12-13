# Test Plan KosFinder (`docs/test-plan.md`)

Petunjuk: Pengujian langsung dilakukan dengan backend Supabase proyek `kosfinder` pada Chrome, dan dilengkapi unit/widget test (`25/25` lulus).

| ID | AC Terkait | Langkah Uji | Hasil yang Diharapkan | Hasil Nyata | Lulus |
|---|---|---|---|---|---|
| TP-01 | US01-AC1 | Buka aplikasi tanpa login dengan koneksi aktif | Daftar kos dari Supabase tampil (nama, area, tipe, harga, status kamar) | Daftar kos tampil dari Supabase setelah data ditambahkan | `[x]` |
| TP-02 | US01-AC2 | Ketuk salah satu kartu kos pada daftar | Halaman detail terbuka menampilkan deskripsi, fasilitas, kontak, dan ketersediaan kamar | Detail kos terbuka lengkap | `[x]` |
| TP-03 | US01-AC3 | Uji saat tabel `kos_listings` kosong | Tampil pesan "Belum ada data kos" + tombol "Muat Ulang", tidak crash | Tampil pesan "Belum ada data kos" saat tabel masih kosong | `[x]` |
| TP-04 | US01-AC4 | Matikan internet lalu buka/muat ulang daftar kos | Tampil pesan gagal terhubung + tombol "Coba Lagi", tidak crash | Tampil layar gagal memuat + tombol "Coba Lagi" (teruji saat koneksi gagal & unit test) | `[x]` |
| TP-05 | US02-AC1 | Cari `"singaraja"` lalu ganti dengan `"Singaraja"` | Kedua pencarian menampilkan hasil kos yang sama (*case-insensitive*) | Pencarian *case-insensitive* berjalan otomatis saat mengetik | `[x]` |
| TP-06 | US02-AC2 | Isi filter harga maksimal `2000000` (dan pilih fasilitas), lalu tekan `Reset` | Kos `Rp900.000` tampil, kos `Rp2.500.000` tidak tampil; `Reset` mengembalikan semua kos | Filter harga maks, fasilitas, dan tombol Reset berfungsi | `[x]` |
| TP-07 | US02-AC3 | Cari kata kunci yang tidak ada (mis. `"Zzzzz"`) | Tampil pesan "Tidak ada kos yang sesuai" + tombol "Reset Filter" | Pesan kosong & tombol Reset Filter tampil | `[x]` |
| TP-08 | US03-AC1 | Buka Akun Pemilik → tab Daftar → isi email valid & password >= 6 karakter | Akun pemilik terdaftar dan langsung masuk sesi pemilik | Registrasi & sesi pemilik aktif di Supabase Auth | `[x]` |
| TP-09 | US03-AC2 | Tekan `Logout` lalu kembali ke daftar kos | Sesi berakhir, pencari tanpa login tetap bisa melihat daftar kos | Logout berhasil dan pencari tetap bisa melihat daftar | `[x]` |
| TP-10 | US03-AC3 | Coba login dengan password salah atau saat offline | Tampil pesan error yang jelas, tidak masuk sesi dan tidak crash | Terverifikasi di `auth_provider_test.dart` (pesan error tanpa crash) | `[x]` |
| TP-11 | US04-AC1 | Login sebagai Pemilik A → Tambah Kos Baru dengan data valid | Kos baru tersimpan di Supabase dan langsung tampil di daftar | Kos baru tersimpan di `kos_listings` dan tampil di daftar | `[x]` |
| TP-12 | US04-AC2 | Pemilik A buka detail kos miliknya → Ubah data, lalu uji Hapus dengan dialog konfirmasi | Perubahan tersimpan; hapus hanya berjalan setelah klik "Hapus" di dialog | Ubah dan hapus (dengan dialog konfirmasi) berhasil | `[x]` |
| TP-13 | US04-AC3 | Login sebagai Pemilik B → buka detail kos milik Pemilik A (dan uji RLS) | Tombol ubah & hapus tidak tampil; permintaan ubah/hapus langsung ke backend ditolak RLS | Tombol edit/hapus tidak tampil di Pemilik B; RLS `001_init.sql` aktif di backend | `[x]` |
| TP-14 | US04-AC4 | Pada form tambah/ubah kos, kosongkan nama/area atau isi harga `0` | Simpan ditolak dengan pesan validasi yang jelas | Terverifikasi di `kos_crud_test.dart` (menolak nama kosong & harga `<= 0`) | `[x]` |
| TP-15 | US05-AC1, US05-AC2 | Pemilik A ubah jumlah kamar kos menjadi `0`, cek daftar & detail; lalu ubah ke `3` | Saat `0` tampil `"Penuh"`; saat `3` tampil `"Tersedia 3 kamar"` | Status `"Penuh"` saat `0` dan jumlah kamar saat `> 0` tampil | `[x]` |
| TP-16 | AGENTS.md (About) | Buka ikon Info (`Tentang`) di AppBar | Tampil identitas `2415051050 - I Ketut Alit Junaedi Wardana` | Identitas NIM dan Nama tampil di halaman About | `[x]` |
