# Test Plan KosFinder (`docs/test-plan.md`)

Petunjuk: Lakukan setiap skenario di HP/emulator/Chrome dengan backend Supabase nyata, lalu isi kolom **Hasil Nyata** dan **Lulus (`[x]` / `[ ]`)**.

| ID | AC Terkait | Langkah Uji | Hasil yang Diharapkan | Hasil Nyata | Lulus |
|---|---|---|---|---|---|
| TP-01 | US01-AC1 | Buka aplikasi tanpa login dengan koneksi aktif | Daftar kos dari Supabase tampil (nama, area, tipe, harga, status kamar) | | |
| TP-02 | US01-AC2 | Ketuk salah satu kartu kos pada daftar | Halaman detail terbuka menampilkan deskripsi, fasilitas, kontak, dan ketersediaan kamar | | |
| TP-03 | US01-AC3 | Uji saat tabel `kos_listings` kosong | Tampil pesan "Belum ada data kos" + tombol "Muat Ulang", tidak crash | | |
| TP-04 | US01-AC4 | Matikan internet lalu buka/muat ulang daftar kos | Tampil pesan gagal terhubung + tombol "Coba Lagi", tidak crash | | |
| TP-05 | US02-AC1 | Cari `"singaraja"` lalu ganti dengan `"Singaraja"` | Kedua pencarian menampilkan hasil kos yang sama (*case-insensitive*) | | |
| TP-06 | US02-AC2 | Isi filter harga maksimal `2000000` (dan pilih fasilitas), lalu tekan `Reset` | Kos `Rp900.000` tampil, kos `Rp2.500.000` tidak tampil; `Reset` mengembalikan semua kos | | |
| TP-07 | US02-AC3 | Cari kata kunci yang tidak ada (mis. `"Zzzzz"`) | Tampil pesan "Tidak ada kos yang sesuai" + tombol "Reset Filter" | | |
| TP-08 | US03-AC1 | Buka Akun Pemilik → tab Daftar → isi email valid & password >= 6 karakter | Akun pemilik terdaftar dan langsung masuk sesi pemilik | | |
| TP-09 | US03-AC2 | Tekan `Logout` lalu kembali ke daftar kos | Sesi berakhir, pencari tanpa login tetap bisa melihat daftar kos | | |
| TP-10 | US03-AC3 | Coba login dengan password salah atau saat offline | Tampil pesan error yang jelas, tidak masuk sesi dan tidak crash | | |
| TP-11 | US04-AC1 | Login sebagai Pemilik A → Tambah Kos Baru dengan data valid | Kos baru tersimpan di Supabase dan langsung tampil di daftar | | |
| TP-12 | US04-AC2 | Pemilik A buka detail kos miliknya → Ubah data, lalu uji Hapus dengan dialog konfirmasi | Perubahan tersimpan; hapus hanya berjalan setelah klik "Hapus" di dialog | | |
| TP-13 | US04-AC3 | Login sebagai Pemilik B → buka detail kos milik Pemilik A (dan uji RLS) | Tombol ubah & hapus tidak tampil; permintaan ubah/hapus langsung ke backend ditolak RLS | | |
| TP-14 | US04-AC4 | Pada form tambah/ubah kos, kosongkan nama/area atau isi harga `0` | Simpan ditolak dengan pesan validasi yang jelas | | |
| TP-15 | US05-AC1, US05-AC2 | Pemilik A ubah jumlah kamar kos menjadi `0`, cek daftar & detail; lalu ubah ke `3` | Saat `0` tampil `"Penuh"`; saat `3` tampil `"Tersedia 3 kamar"` | | |
| TP-16 | AGENTS.md (About) | Buka ikon Info (`Tentang`) di AppBar | Tampil identitas `2415051050 - I Ketut Alit Junaedi Wardana` | | |
