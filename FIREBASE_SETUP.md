# Firebase — konfigurasi yang sudah ada dan verifikasi Android

Dokumen ini mencatat keadaan **proyek Firebase yang telah dibuat**, bukan instruksi membuat proyek/akun baru. Jangan menjalankan pembuatan proyek, menambah akun demo lagi, mengimpor ulang profil, atau menerbitkan ulang Security Rules hanya untuk mengikuti panduan ini.

## Konfigurasi saat ini

| Komponen | Nilai/status |
|---|---|
| Firebase project ID | `presensi-mahasiswa-kelompok2` |
| Android application ID | `com.kelompok2.mobileproh.presensi_mahasiswa` |
| Realtime Database | Singapore (`asia-southeast1`); URL di `lib/firebase_options.dart` |
| Authentication | Email/password; akun demo sudah dibuat |
| Profil pengguna | `users/{uid}` sudah disiapkan di Realtime Database |
| Security Rules | Versi kelas/sesi baru sudah lulus emulator lokal; status publikasi ke Firebase utama belum diverifikasi |
| Target konfigurasi aplikasi | Android; opsi Firebase ditulis manual dari `android/app/google-services.json` |

Akun demo yang sudah ada (alamat email dan peran saja, tanpa UID/kredensial):

| Email | Peran |
|---|---|
| `dosen1@test.com` | dosen |
| `mahasiswa1@test.com` | mahasiswa |
| `mahasiswa2@test.com` | mahasiswa |

Profil dalam `firebase_seed_users.json` mencatat data demo tersebut; file itu bukan langkah impor yang harus dijalankan kembali. Autentikasi email/password memakai Firebase Auth, sedangkan profil role dibaca dari `users/{uid}`. Aplikasi tidak menyediakan pendaftaran mandiri.

## Konfigurasi Android yang sudah tersedia

- `android/app/google-services.json` memuat klien untuk application ID di atas; plugin `com.google.gms.google-services` diterapkan di `android/app/build.gradle.kts`.
- `lib/main.dart` menginisialisasi Firebase dengan `DefaultFirebaseOptions.currentPlatform`. `lib/firebase_options.dart` hanya menyediakan opsi Android; platform lain belum dikonfigurasi.
- Upaya `flutterfire configure` tidak berhasil pada alur proyek ini. Nilai `FirebaseOptions` yang ada disusun **manual dari `google-services.json`**, bukan bukti keluaran FlutterFire CLI yang sukses. Status aktualnya adalah konfigurasi manual; komentar source telah diselaraskan.
- Bila perlu *memeriksa* kecocokan (bukan mengganti konfigurasi yang sudah ada): cocokkan `projectId` dengan `project_info.project_id`, `appId` dengan `client[].client_info.mobilesdk_app_id` pada klien ber-`package_name` yang sesuai, `messagingSenderId` dengan `project_info.project_number`, dan `apiKey` dengan `api_key[].current_key` pada klien tersebut. `databaseURL` berasal dari URL Realtime Database regional di Firebase Console/konfigurasi proyek, bukan dari `project_info.firebase_url` jika properti itu tidak ada. Jangan menyalin nilai konfigurasi mentah, berkas JSON, atau kredensial akun ke dokumentasi/laporan.

## Data dan Security Rules

Node lama tetap dipertahankan: `users/{uid}` untuk profil dan indeks `attendanceSessionIds`, `sessions/{sessionId}` untuk sesi, serta `attendance/{sessionId}/{studentId}` untuk catatan kehadiran. Data sesi lama tanpa `classId` dibaca sebagai arsip kompatibilitas.

Alur berbasis kelas menambah path berikut:

- `classes/{classId}`: metadata kelas milik dosen, termasuk kode gabung dan satu `activeSessionId` opsional;
- `classJoinCodes/{code}`: lookup kode gabung exact-match dengan `classId` dan `lecturerId`; parent tidak dapat dienumerasi;
- `classMembers/{classId}/{studentId}`: membership aktif/nonaktif yang hanya dapat dibuat untuk identitas profil mahasiswa terkait;
- `sessionParticipants/{sessionId}/{studentId}`: snapshot peserta saat sesi dibuka; snapshot inilah yang menentukan kelayakan presensi;
- `activeSessionCodes/{code}`: lookup kode sesi aktif exact-match dengan `sessionId` dan `lecturerId`;
- `users/{uid}/classIds`, `participantSessionIds`, dan `activeSessionIds`: indeks baca per pengguna.

Objek lookup menyimpan ID dan pemilik, bukan hanya string ID, supaya Security Rules dapat memverifikasi klaim kode secara client-only tanpa Cloud Functions. Mahasiswa yang bergabung setelah snapshot dibuat tidak otomatis menjadi peserta sesi yang sedang berlangsung.

**Jangan gunakan blok aturan salinan dari panduan lama.** Berkas [database.rules.json](database.rules.json) adalah sumber rujukan versi repository: ia memuat indeks query, batasan baca/tulis berdasarkan peran dan kepemilikan, validasi membership/snapshot, perlindungan collision kode, serta hak penulisan indeks. Hasil emulator lokal tidak berarti rules tersebut sudah terpasang di Firebase utama. Sebelum publikasi, bandingkan rules aktif di Firebase Console, simpan salinannya, dan minta persetujuan eksplisit pemilik proyek. Jangan membuka akses global demi demo.

Generator di `lib/utils/code_generator.dart` menghasilkan **6 karakter alfanumerik kapital** (bukan enam digit). Alur baru mengklaim kode lewat indeks exact-match `classJoinCodes` atau `activeSessionCodes`; transaksi dan rules mencegah satu kode aktif dimiliki sesi/kelas lain. Presensi tiap mahasiswa pada satu sesi tetap memakai transaksi untuk mencegah catatan ganda.

## Pemeriksaan lokal

Dari root proyek, gunakan SDK Flutter yang kompatibel dengan `pubspec.yaml`:

```bash
flutter pub get
flutter analyze
flutter test
```

Suite aturan lokal tersedia di `test_rules/` dan menggunakan Firebase Database Emulator (Node.js, Java, dan dependensi npm diperlukan). Runner `npm test` memulai emulator dari `firebase-database-emulator.jar` di folder itu jika belum berjalan:

```bash
cd test_rules
npm install
npm test
```

Runner menjalankan `rules.test.js` dan `class_rules.test.js` berurutan dengan satu emulator. Suite kelas memeriksa kepemilikan kelas, join/reactivasi membership, snapshot peserta, collision kode aktif, koreksi status, penolakan outsider, query sesi per kelas, serta pembersihan indeks saat sesi ditutup. Per 12 November 2026, eksekusi lokal terakhir menghasilkan **56/56 lulus** (38 regresi lama + 18 skenario baru).

Jika dan hanya jika rules telah diaudit serta publikasi ke proyek utama disetujui, perintah deployment dari root repository adalah:

```bash
firebase deploy --only database
```

Perintah deployment tersebut tidak dijalankan sebagai bagian dari pengujian lokal dan tidak boleh dijalankan sekadar mengikuti dokumen ini.

Hasil unit/widget test, analisis statis, atau uji emulator adalah pemeriksaan kode/aturan lokal; **tidak membuktikan alur Firebase pada perangkat Android**. Catat hasil perintah yang benar-benar dijalankan, jangan mengklaim pengujian yang belum dilakukan.

## Verifikasi Android yang masih tertunda

Lakukan pada perangkat atau emulator Android yang dapat menjangkau Firebase. Pakai kredensial akun demo yang disalurkan secara aman di luar repositori; panduan ini sengaja tidak memuatnya. Langkah berikut adalah **rencana pemeriksaan, bukan hasil E2E yang sudah lulus**:

1. Jalankan `flutter run` dengan target Android, lalu masuk sebagai `dosen1@test.com`. Pastikan profil dan tampilan dosen terbaca.
2. Buat sesi berjudul dan berinformasi pertemuan; periksa status awal tertutup, kemudian buka sesi. Salin kode alfanumerik dari detail sesi.
3. Keluar dan masuk sebagai `mahasiswa1@test.com`. Cari kode sesi aktif, lihat detail, lalu kirim presensi. Periksa status **Hadir** dan riwayat; coba kirim lagi untuk memeriksa penolakan catatan ganda.
4. Ulangi dengan `mahasiswa2@test.com` bila perlu memeriksa lebih dari satu peserta. Kembali ke akun dosen; amati daftar kehadiran dan ubah salah satu status ke **Izin**, **Sakit**, atau **Alpha**, lalu periksa pembaruan riwayat peserta terkait.
5. Tutup sesi sebagai dosen. Pastikan kode yang sudah tidak aktif tidak lagi menemukan sesi terbuka/menolak presensi berikutnya.

Catat hasil nyata dan kegagalan beserta lingkungan perangkat ketika verifikasi dilakukan. Sampai itu selesai, statusnya **Android E2E belum terverifikasi**. Jangan mempublikasikan aturan, membuat ulang akun/proyek, atau memasukkan kata sandi dan rahasia ke repositori untuk menjalankan prosedur ini.
