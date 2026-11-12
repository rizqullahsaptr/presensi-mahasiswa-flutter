# Hasil Pengujian PresensiIN

Tanggal pemeriksaan: 12 November 2026 (WIB).

## Ringkasan

| Lapisan | Hasil aktual |
|---|---|
| Format Dart | 63 file diperiksa, 0 berubah |
| Analisis statis | `flutter analyze`: tidak ada masalah |
| Tes Flutter | 73 lulus, 0 gagal |
| Security Rules lokal | 56 lulus, 0 gagal, 2 suite |
| Build debug | Berhasil |
| Build release | Berhasil melalui SDK Flutter kedua dengan versi yang sama |
| Instalasi AVD | Berhasil |
| Launch Android | Berhasil sampai dashboard dosen ter-render |
| E2E multiakun backend baru | Belum dilakukan |
| Uji pengguna redesign | Belum dilakukan |

## Lingkungan

- Windows x64.
- Flutter 3.47.1 stable, revision `6655482ec0`.
- Dart 3.13.1 stable.
- DevTools 2.60.0.
- Node.js 24.15.0 dan npm 12.2.2.
- OpenJDK 25.0.2 dari JBR Android Studio untuk runner Security Rules.
- AVD `Medium_Phone`, model `sdk_gphone64_x86_64`, Android 17/API 37.
- Paket Android `com.kelompok2.mobileproh.presensi_mahasiswa`, versionName 1.0.0, versionCode 1, minSdk 24, targetSdk 36.

## Perintah dan hasil

```text
dart format --output=none --set-exit-if-changed lib test
Formatted 63 files (0 changed)

flutter analyze
No issues found

flutter test
73 tests passed

npm test (di test_rules, memakai Firebase Database Emulator lokal)
56 tests passed; 0 failed
```

Percobaan pertama runner rules tidak dapat memulai Java karena `java` belum ada di PATH shell. Tidak ada tes rules yang dijalankan pada percobaan itu. Setelah PATH diarahkan ke `C:\Program Files\Android\Android Studio\jbr\bin`, pengulangan selesai 56/56. Database produksi tidak disentuh.

## Artefak build

| Artefak | Ukuran | SHA-256 |
|---|---:|---|
| `build/app/outputs/flutter-apk/app-debug.apk` | 153.007.180 byte | `6905B54D70FD0C960F2DF948F764AD214CF2723AC1E81948785A9EADDD145BB8` |
| `build/app/outputs/flutter-apk/app-release.apk` | 52.953.670 byte | `0B1F63D0F971490E135879307104E0B9D622ACFA788072229B2F0614997A46CA` |
| `deliverables/PresensiIN-UAS-candidate.apk` | 52.953.670 byte | `0B1F63D0F971490E135879307104E0B9D622ACFA788072229B2F0614997A46CA` |

Build debug selesai dalam 119 detik. Build release pertama gagal karena Windows Application Control memblokir `gen_snapshot.exe` dari Flutter SDK di AppData. Kebijakan keamanan tidak diubah. Build release kemudian berhasil dalam 141 detik menggunakan SDK Flutter 3.47.1 kedua yang sudah tersedia di `Documents/Codex/SDKs/flutter`.

APK release masih menggunakan debug signing key sesuai `android/app/build.gradle.kts`. Artefak layak untuk demonstrasi internal/UAS, tetapi bukan paket Play Store.

`apksigner verify --verbose --print-certs` menyatakan APK **Verifies**, memakai APK Signature Scheme v2, dengan satu signer `CN=Android Debug`. Percobaan pertama `apksigner` tidak berjalan karena JAVA_HOME belum tersedia; pengulangan dengan JBR Android Studio berhasil.

## Smoke test Android nyata

Langkah yang benar-benar dilakukan:

1. Menyalakan AVD yang sudah ada tanpa wipe/reset.
2. Memasang kandidat dengan `adb install -r` dan memperoleh `Success`.
3. Membuka `.MainActivity`; `topResumedActivity` menunjuk paket PresensiIN.
4. Memastikan proses aplikasi tetap hidup dan UI melewati splash.
5. Melihat dashboard dosen dari sesi autentikasi yang masih tersimpan.

Bukti aktual:

- `deliverables/runtime-smoke/01-candidate-launch.png` — splash Flutter saat startup.
- `deliverables/runtime-smoke/02-candidate-ready.png` — dashboard dosen setelah startup.

Pada dashboard runtime, stream kelas menampilkan keadaan error yang dapat dipulihkan. File rules/schema kelas baru hanya diuji lokal dan belum diterbitkan ke Firebase produksi pada sesi ini. Karena migrasi backend belum dilakukan, hasil ini **bukan** bukti bahwa alur kelas baru gagal secara logika, dan juga bukan bukti E2E berhasil. E2E multiakun harus diulang setelah rules/schema ditinjau, dibackup, dan diterapkan secara eksplisit.

## Bukti UI sintetis

Sepuluh PNG di `deliverables/screenshots/` dibuat dari widget produksi ukuran 390×844 menggunakan fixture sintetis yang dideklarasikan di `test/ui_capture_test.dart`. Capture 02–05 untuk alur dosen baru telah diperiksa visual. Bukti ini memvalidasi layout/render, bukan koneksi Firebase, login manusia, atau penggunaan perangkat fisik.

## Status matriks manual

- E2E-01 sampai E2E-16: **belum dilakukan untuk backend kelas baru**.
- Uji beberapa calon pengguna: **belum dilakukan untuk versi redesign**.
- Perangkat Android fisik: **belum diuji**.

Tidak ada responden, hasil manual, atau status pengumpulan LMS yang dibuat atau diasumsikan dalam dokumen ini.
