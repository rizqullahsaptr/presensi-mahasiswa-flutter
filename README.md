# PresensiIN

**Presensi per kelas untuk Android** · 1.1.0+20261117 · Flutter dan Firebase

Dosen mengelola peserta, pertemuan, dan rekap dari halaman kelas. Mahasiswa bergabung sekali dengan kode kelas, lalu memakai kode sesi untuk setiap pertemuan.

<picture>
  <source media="(max-width: 600px)" srcset="docs/screens/presensi-phone.jpg">
  <img width="100%" src="docs/screens/presensi-showcase.jpg" alt="Pertemuan aktif, input kode mahasiswa, dan konfirmasi presensi berhasil.">
</picture>

**Tampilan Flutter dengan data simulasi** · [Pertemuan](deliverables/screenshots/04-active-detail-code.png) · [Kode sesi](deliverables/screenshots/07-code-entry.png) · [Konfirmasi](deliverables/screenshots/14-attendance-success.png)

**Bukti dari emulator Android** · [Beranda setelah restart](deliverables/runtime-regression-2026-11-17/02-after-emulator-restart-home.png) · [Filter Alpha di versi 1.1.0](deliverables/runtime-regression-2026-11-17/06-release-1.1.0-alpha.png)

## Dari kelas ke rekap

1. **Dosen membuat kelas** dan membagikan kode gabung enam karakter. Mahasiswa memasukkannya lewat menu [Gabung kelas](deliverables/screenshots/11-join-class.png).
2. **Dosen membuka pertemuan.** Setiap kelas mendukung satu sesi aktif. Saat sesi dibuka, aplikasi mencatat daftar peserta yang berhak hadir.
3. **Mahasiswa memasukkan kode sesi**, memeriksa [detail pertemuan](deliverables/screenshots/13-student-session.png), lalu menekan **Presensi Sekarang**.
4. **Dosen meninjau kehadiran** dan dapat [mengoreksi status](deliverables/screenshots/17-attendance-status-menu.png) menjadi Hadir, Izin, Sakit, atau Alpha. Mahasiswa dapat memfilter [riwayat](deliverables/screenshots/08-history.png) berdasarkan status.

## Siapa yang dihitung dalam rekap?

Misalnya, mahasiswa bergabung setelah pertemuan kelima dibuka. Aplikasi mulai menghitung mahasiswa itu pada pertemuan berikutnya. Untuk peserta yang sudah terdaftar saat sesi dibuka, riwayat menampilkan **Belum presensi** selama sesi berjalan dan **Alpha** setelah sesi ditutup jika belum ada catatan kehadiran.

## Menjalankan di Android

Siapkan Flutter dengan Dart yang kompatibel dengan [pubspec.yaml](pubspec.yaml), Android SDK, Java, serta perangkat atau emulator Android. Periksa [konfigurasi Firebase](FIREBASE_SETUP.md) dan siapkan akun uji dosen serta mahasiswa.

```sh
git clone https://github.com/rizqullahsaptr/presensi-mahasiswa-flutter.git
cd presensi-mahasiswa-flutter
flutter pub get
flutter devices
flutter run
```

## Arsitektur

- [Layar Flutter](lib/screens/) dan [Provider](lib/providers/) mengatur navigasi serta keadaan antarmuka untuk tiap peran.
- [Layanan kelas](lib/services/class_service.dart) mengelola keanggotaan dan kode gabung. Firebase Authentication mengidentifikasi pengguna.
- [Layanan sesi](lib/services/session_service.dart) menghubungkan pertemuan, peserta, dan catatan presensi di Firebase Realtime Database.
- [Aturan database](database.rules.json) mengatur akses berdasarkan peran. [Test Rules](test_rules/) memeriksa aturan pada emulator lokal.

## Pengujian dan rilis

```sh
flutter analyze
flutter test
```

[Catatan rilis 17 November 2026](docs/releases/2026-11-17-1.1.0.md) mencatat 96 tes Flutter dan 59 tes aturan database lulus. Pengujian APK versi 1.1.0 di emulator Android mencakup pemasangan pembaruan, pembukaan aplikasi, dan filter Alpha. APK ditandatangani dengan sertifikat debug untuk pengujian internal.

## Tim

Proyek Akhir Mobile Programming H, Kelompok 2. Dikembangkan oleh Muhammad Rizqullah Saputra, Abdul Rochim, dan Muhammad Raihan Fitrianto. Dosen pengampu Supriyono, M.Kom.
