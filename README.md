# PresensiIN

PresensiIN adalah aplikasi Android berbasis Flutter dan Firebase untuk mengelola presensi per kelas. Proyek ini dikembangkan sebagai Proyek Akhir Mobile Programming kelas H, Kelompok 2, Teknik Informatika UIN Maulana Malik Ibrahim Malang, sekaligus kandidat portofolio.

## Tim

- Dosen pengampu: Supriyono, M.Kom.
- Muhammad Rizqullah Saputra — 240605110102
- Abdul Rochim — 240605110121
- Muhammad Raihan Fitrianto — 240605110255

## Status kandidat

- Pembaruan kelompok: **1.1.0+20261117**, branch `feat/presensiin-portfolio-redesign`.
- Pemeriksaan akhir 17 November 2026: **96/96 tes Flutter**, **59/59 tes Security Rules pada emulator lokal**, dan analyzer bersih.
- Pengujian Android live mencakup login dosen/dua mahasiswa, gabung kelas, presensi, koreksi Hadir/Izin dan pemulihan, rekap, snapshot peserta sebelum/sesudah anggota baru, serta Alpha otomatis setelah sesi ditutup. Riwayat Alpha yang sempat hilang sudah diperbaiki dan diuji ulang.
- Persistensi akun dan riwayat diperiksa sesudah aplikasi serta emulator ditutup/dibuka kembali. Bukti aktual ada di `deliverables/runtime-regression-2026-11-17/`; `deliverables/screenshots/` berisi render fixture sintetis.
- Catatan rilis terbaru: [Pembaruan 17 November 2026](docs/releases/2026-11-17-1.1.0.md). Dokumen QA bertanggal sebelumnya dan `deliverables/PresensiIN-UAS-candidate.apk` merupakan baseline historis, bukan APK pembaruan ini.
- APK pembaruan memakai debug signing key proyek untuk uji internal kelompok, bukan distribusi Play Store. Pengujian HP fisik, keamanan akses langsung seluruh endpoint, dan stabilitas jangka panjang belum diklaim lulus.

Proyek Firebase yang sudah ada tetap digunakan; proyek, akun, dan database tidak perlu dibuat ulang. Jangan menyimpan kata sandi, token, atau berkas kredensial ke repo maupun laporan.

## Alur utama

### Dosen

1. Membuat kelas dan membagikan kode gabung enam karakter.
2. Mengaktifkan atau menonaktifkan peserta kelas.
3. Membuat pertemuan di dalam kelas.
4. Membuka satu sesi aktif per kelas dan membagikan kode presensi.
5. Melihat snapshot peserta, progres kehadiran, serta mengoreksi status Hadir, Izin, Sakit, atau Alpha.
6. Menutup atau membuka kembali sesi, melihat rekap agregat kelas, dan membuka arsip sesi lama dalam mode baca saja.

### Mahasiswa

1. Bergabung ke kelas menggunakan kode kelas.
2. Memasukkan kode sesi aktif untuk mencatat kehadiran.
3. Mendapat perlindungan terhadap presensi ganda dan akses dari luar peserta sesi.
4. Melihat aktivitas terakhir serta riwayat yang dapat difilter berdasarkan status.

## Arsitektur dan data

- Flutter/Dart dengan Provider untuk state management.
- Firebase Authentication untuk identitas dan role `dosen`/`mahasiswa`.
- Firebase Realtime Database untuk data kelas dan presensi.
- Lapisan domain: `lib/models/`.
- Kontrak dan implementasi data: `lib/services/`.
- State aplikasi: `lib/providers/`.
- UI berbasis peran: `lib/screens/dosen/` dan `lib/screens/mahasiswa/`.
- Design system navy: `lib/theme/` dan `lib/widgets/`.

Path database utama:

- `users/{uid}`
- `classes/{classId}` dan `classJoinCodes/{code}`
- `classMembers/{classId}/{studentId}`
- `sessions/{sessionId}` dan `activeSessionCodes/{code}`
- `sessionParticipants/{sessionId}/{studentId}`
- `attendance/{sessionId}/{studentId}`

Snapshot `sessionParticipants` membekukan peserta yang berhak pada saat sesi dibuka. Mahasiswa yang bergabung setelah itu baru masuk pada sesi berikutnya. Data sesi lama tanpa `classId` tetap dapat dilihat dosen sebagai arsip, tetapi tidak dapat dimutasi melalui alur baru.

## Menjalankan proyek

Prasyarat: Flutter 3.47.1/Dart 3.13.1 atau versi kompatibel, Android SDK, Java, Node.js, dan konfigurasi Firebase Android yang sah.

```powershell
flutter pub get
flutter run
```

Konfigurasi `lib/firebase_options.dart` berasal dari konfigurasi Android proyek yang sudah ada. Tinjau `FIREBASE_SETUP.md` sebelum mengubah backend. File `database.rules.json` pada branch ini telah diuji lokal, tetapi penerbitannya ke Firebase produksi harus dilakukan terpisah setelah backup dan persetujuan pemilik proyek.

## Pengujian

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

$env:PATH="C:\Program Files\Android\Android Studio\jbr\bin;$env:PATH"
Push-Location test_rules
npm test
Pop-Location
```

Tes Flutter mencakup domain, provider, navigasi, widget, feedback validasi, dan render UI. Tes Security Rules menggunakan Firebase Database Emulator lokal; tidak menulis ke database produksi. Screenshot pada `deliverables/screenshots/` dibuat oleh widget test dengan fixture sintetis yang dideklarasikan di `test/ui_capture_test.dart`, bukan hasil pengguna atau Firebase produksi.

## Build Android

```powershell
flutter build apk --debug
flutter build apk --release
```

Pada komputer pengembangan ini, Application Control memblokir `gen_snapshot.exe` dari SDK di AppData. Build release berhasil memakai SDK Flutter 3.47.1 kedua yang sudah tersedia di `Documents/Codex/SDKs/flutter`, tanpa menonaktifkan kebijakan keamanan Windows.

SHA-256 kandidat release:

`0B1F63D0F971490E135879307104E0B9D622ACFA788072229B2F0614997A46CA`

## Bukti dan dokumentasi

- Skenario: `docs/qa/test-scenarios.md`
- Hasil aktual: `docs/qa/test-results.md`
- Masalah dan perbaikan: `docs/qa/known-issues-and-fixes.md`
- Template uji pengguna: `docs/qa/user-test-template.md`
- Naskah demonstrasi: `docs/release/DEMO_SCRIPT.md`
- Referensi UI yang disetujui: `docs/assets/presensiin-ui-approved-2026-11-12.png`

## Batasan

- Belum ada deploy aturan/schema kelas baru ke Firebase produksi pada sesi pengembangan ini.
- Belum ada pengujian end-to-end dengan satu akun dosen dan dua akun mahasiswa terhadap backend baru.
- Belum ada uji pengguna manusia untuk versi redesign.
- Belum ada release signing key produksi.
- QR, GPS, biometrik, admin, ekspor, dan analitik lanjutan tidak termasuk scope.

## Penggunaan AI dan sumber eksternal

AI digunakan untuk membantu analisis kebutuhan, penyusunan kode, pengujian, dokumentasi, dan iterasi UI. Flutter, Firebase, Provider, serta pustaka open-source lain digunakan sesuai dependensi proyek. Seluruh bantuan harus diungkapkan secara transparan; anggota tim tetap bertanggung jawab memahami, memverifikasi, dan menjelaskan implementasi saat presentasi.
