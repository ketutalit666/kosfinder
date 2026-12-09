# Ide: KosFinder

## Pengguna
- **Pencari kos**: Mahasiswa atau masyarakat yang mencari kos di sekitar kampus (tidak perlu login untuk melihat daftar, mencari, memfilter, dan melihat detail kos).
- **Pemilik kos**: Pemilik atau pengelola kos yang ingin mempublikasikan dan mengelola data kos miliknya (wajib login).

## Masalah
Informasi kos tersebar di media sosial, grup WhatsApp, dan dari mulut ke mulut sehingga pencari kos kesulitan membandingkan harga dan fasilitas secara cepat. Di sisi lain, pemilik kos kesulitan memperbarui informasi dan ketersediaan kamar kosnya di satu tempat yang rapi.

## Yang Diharapkan Bisa Dilakukan
- Pencari kos dapat melihat daftar kos, mencari berdasarkan area/lokasi, menyaring berdasarkan harga maksimal dan fasilitas, serta membuka halaman detail kos.
- Pemilik kos dapat mendaftar akun, login, logout, menambah kos baru, serta mengubah dan menghapus **kos miliknya sendiri**.
- (Opsional/Bonus jika sempat) Pemilik dapat memperbarui jumlah kamar tersedia dan pencari melihat status ketersediaan (misalnya "Penuh" jika 0 kamar).
- Halaman About menampilkan identitas pembuat aplikasi (`NIM - Nama`).

## Batasan
- Aplikasi mobile Android dibuat menggunakan **Flutter** (dengan dukungan uji coba di web/Chrome selama pengembangan), dan backend menggunakan **Supabase** (Auth, Database PostgreSQL, Row Level Security).
- **Yang TIDAK masuk versi pertama**:
  - Pembayaran online / booking berbayar
  - Fitur chat antara pencari dan pemilik
  - Ulasan dan rating
  - Rekomendasi berbasis AI
  - Verifikasi identitas pemilik (KTP)
  - Upload foto ke storage
  - Peta interaktif / GPS
