# Daftar Task KosFinder (`docs/TASKS.md`)

Status: `[ ]` Belum dikerjakan · `[x]` Selesai & disetujui SE

## Slice 1 — Daftar dan Detail Kos (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T01 | Tambah `provider` & `supabase_flutter`, `SupabaseConfig` via `--dart-define`, dan panduan di README | US01-AC1, NFR | `pubspec.yaml`, `lib/config/supabase_config.dart`, `README.md`, `test/supabase_config_test.dart` | `flutter analyze` & `flutter test` cek baca flag tanpa hardcode key | `[x]` |
| T02 | Buat model `Kos`, formatter Rupiah, dan `KosRepository` ambil daftar kos dari Supabase | US01-AC1, US01-AC3, US01-AC4 | `lib/models/kos.dart`, `lib/utils/price_formatter.dart`, `lib/repositories/kos_repository.dart`, `test/kos_model_test.dart` | `flutter test` parsing JSON `kos_listings` & format harga Rupiah | `[x]` |
| T03 | Buat `KosListProvider`, `KosListScreen`, `AboutScreen` (`2415051050 - I Ketut Alit Junaedi Wardana`), dan wiring `main.dart` | US01-AC1, US01-AC3, US01-AC4 | `lib/providers/kos_list_provider.dart`, `lib/screens/kos_list_screen.dart`, `lib/screens/about_screen.dart`, `lib/main.dart`, `test/kos_list_provider_test.dart`, `test/widget_test.dart` | Jalankan app tanpa login: daftar kos tampil, state kosong/offline muncul pesan, About tampil NIM-Nama | `[x]` |
| T04 | Buat `KosDetailScreen` dan navigasi saat kartu kos diketuk | US01-AC2 | `lib/screens/kos_detail_screen.dart`, `lib/screens/kos_list_screen.dart`, `test/kos_detail_screen_test.dart` | Ketuk salah satu kos: deskripsi, fasilitas, tipe, kontak, dan status kamar tampil | `[x]` |

## Slice 2 — Pencarian dan Filter (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T05 | Buat model `KosFilter` dan logika pencarian/filter/reset di `KosListProvider` | US02-AC1, US02-AC2, US02-AC3 | `lib/models/kos_filter.dart`, `lib/providers/kos_list_provider.dart`, `test/kos_filter_test.dart` | `flutter test` cari `"singaraja"` vs `"Singaraja"`, filter maks `2000000`, filter fasilitas, hasil kosong | `[x]` |
| T06 | Tambah search bar, filter harga maks & chip fasilitas, dan tombol reset di `KosListScreen` | US02-AC1, US02-AC2, US02-AC3 | `lib/screens/kos_list_screen.dart`, `test/kos_list_filter_widget_test.dart` | Coba di app: `"singaraja"` & `"Singaraja"` sama, maks `Rp2.000.000` menyaring kos `Rp2.500.000`, hasil kosong tampil pesan | `[x]` |

## Slice 3 — Login Pemilik (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T07 | Buat `AuthRepository` dan `AuthProvider` (register, login, logout, pantau sesi) | US03-AC1, US03-AC2, US03-AC3 | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `test/auth_provider_test.dart` | `flutter test` alur register, login, logout, dan pesan error saat gagal | `[ ]` |
| T08 | Buat `OwnerAuthScreen` dan akses dari `KosListScreen` | US03-AC1, US03-AC2, US03-AC3 | `lib/screens/owner_auth_screen.dart`, `lib/screens/kos_list_screen.dart`, `lib/main.dart`, `test/owner_auth_screen_test.dart` | Register, login, logout di app; pencari tanpa login tetap bisa melihat daftar kos | `[ ]` |

## Slice 4 — Tambah, Ubah, Hapus Kos Milik Sendiri (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T09 | Tambah `createKos`, `updateKos`, `deleteKos` di `KosRepository` serta validasi input di `KosListProvider` | US04-AC1, US04-AC2, US04-AC3, US04-AC4 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_list_provider.dart`, `test/kos_crud_test.dart` | `flutter test` validasi field kosong / harga `<= 0` & pemanggilan CRUD | `[ ]` |
| T10 | Buat `KosFormScreen`, tombol tambah/ubah/hapus (dengan konfirmasi & cek `ownerId`) di `OwnerAuthScreen` & `KosDetailScreen` | US04-AC1, US04-AC2, US04-AC3, US04-AC4 | `lib/screens/kos_form_screen.dart`, `lib/screens/owner_auth_screen.dart`, `lib/screens/kos_detail_screen.dart`, `test/kos_ownership_widget_test.dart` | Uji 2 akun: Pemilik A tambah/ubah/hapus kos miliknya; Pemilik B tidak bisa ubah/hapus kos A | `[ ]` |

## Slice 5 — Ketersediaan Kamar (Bonus)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T11 | Tampilkan & perbarui jumlah kamar tersedia (`0` = `"Penuh"`) di form, daftar, dan detail kos | US05-AC1, US05-AC2 | `lib/screens/kos_form_screen.dart`, `lib/screens/kos_list_screen.dart`, `lib/screens/kos_detail_screen.dart`, `test/kos_availability_test.dart` | Pemilik ubah kamar ke `0` lalu `> 0`; daftar & detail pencari menampilkan `"Penuh"` / jumlah kamar | `[ ]` |
