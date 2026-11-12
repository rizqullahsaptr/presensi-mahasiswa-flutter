# Naskah Demonstrasi PresensiIN

Target durasi: 7–10 menit. Jangan menampilkan password, token, file konfigurasi privat, atau data mahasiswa nyata.

## Persiapan sebelum demo

1. Gunakan APK dengan hash yang sudah dicatat di `docs/qa/test-results.md`.
2. Pastikan rules/schema kelas baru telah ditinjau, dibackup, dan diterapkan pada backend demo yang berwenang.
3. Siapkan satu akun dosen dan dua akun mahasiswa tanpa menulis password di slide/catatan.
4. Buat data demo yang jelas berlabel demo, bukan data mahasiswa nyata.
5. Uji koneksi, restart aplikasi, dan siapkan video cadangan bila jaringan kampus tidak stabil.

Jika langkah 2 belum selesai, jangan mengaku alur backend baru sudah lulus. Tampilkan prototype/widget capture hanya sebagai bukti UI sintetis dan jelaskan batasnya.

## 1. Masalah dan tujuan — 45 detik

"Presensi manual memerlukan pencatatan ulang, sulit dipantau per pertemuan, dan rawan inkonsistensi. PresensiIN menghubungkan kelas, peserta, sesi, dan riwayat dalam satu aplikasi Android dengan dua role: dosen dan mahasiswa."

Tekankan bahwa tujuan utama bukan banyaknya fitur, melainkan alur presensi yang jelas, aman, dan dapat diuji.

## 2. Rancangan solusi — 60 detik

Tampilkan diagram/poin berikut:

- Dosen membuat kelas dan membagikan kode gabung.
- Mahasiswa bergabung menjadi anggota kelas.
- Dosen membuat pertemuan; saat sesi dibuka, peserta aktif disalin ke snapshot.
- Hanya peserta snapshot yang dapat presensi dengan kode sesi.
- Penutupan sesi menghasilkan status akhir dan rekap yang konsisten.

Jelaskan bahwa Firebase Authentication menangani login, sedangkan Realtime Database menyimpan kelas/sesi/kehadiran. Security Rules membatasi akses berdasarkan role, pemilik kelas, dan snapshot peserta.

## 3. Demo dosen — 2–3 menit

1. Login sebagai dosen.
2. Tunjukkan dashboard navy yang ringkas dan navigasi Beranda/Kelas/Rekap.
3. Buat kelas demo; tunjukkan kode gabung.
4. Buka tab Peserta dan tunjukkan status aktif/nonaktif.
5. Buat Pertemuan 1 lalu buka sesi.
6. Tunjukkan kode presensi, status sesi aktif, dan progress bar gradien berbasis data.
7. Setelah mahasiswa presensi, buka `Kelola Kehadiran` dan koreksi satu status untuk mendemonstrasikan kontrol dosen.

Poin kode yang dapat dijelaskan:

- `ClassRepository` dan `SessionRepository` memisahkan UI dari akses Firebase.
- `LecturerClassProvider` dan `LecturerSessionProvider` memetakan operasi ke state UI.
- `sessionParticipants` menjaga snapshot peserta agar late join tidak mengubah sesi berjalan.

## 4. Demo mahasiswa — 2 menit

1. Login sebagai mahasiswa pertama dan gabung menggunakan kode kelas.
2. Masukkan kode sesi enam karakter.
3. Tunjukkan sukses presensi dan aktivitas terakhir.
4. Coba kirim ulang kode yang sama; tunjukkan penolakan presensi ganda.
5. Tunjukkan Riwayat dan filter Hadir/Izin/Sakit/Alpha.
6. Dengan mahasiswa kedua yang tidak masuk snapshot, tunjukkan penolakan sebagai bukan peserta sesi.

## 5. Penutupan dan konsistensi — 60 detik

1. Kembali ke dosen dan tutup sesi.
2. Pastikan kode lama tidak dapat dipakai.
3. Tunjukkan rekap kelas dan riwayat mahasiswa dengan status yang sama.
4. Buka `Sesi Lama` dan jelaskan bahwa data legacy dipertahankan dalam mode baca saja.

## 6. Pengujian dan batasan — 60 detik

Sampaikan hasil yang benar-benar terverifikasi:

- 73 tes Flutter lulus.
- 56 tes Security Rules lokal lulus.
- Analyzer bersih.
- APK debug dan release berhasil dibangun.
- Kandidat berhasil dipasang dan dibuka pada Android 17/API 37.

Sampaikan juga batasan aktual: release masih debug-signed; perangkat fisik, E2E multiakun backend baru, dan uji pengguna redesign harus disebut hanya bila sudah benar-benar dilakukan setelah dokumen ini dibuat.

## 7. Transparansi sumber — 20 detik

"Proyek menggunakan Flutter, Firebase, Provider, pustaka open-source, dan bantuan AI untuk analisis, implementasi, pengujian, serta dokumentasi. Tim tetap melakukan verifikasi dan bertanggung jawab menjelaskan kode serta keputusan desain."

## Pertanyaan yang perlu siap dijawab

- Mengapa memakai snapshot peserta, bukan membaca anggota kelas secara langsung?
- Bagaimana mencegah dua sesi aktif atau benturan kode?
- Mengapa status Alpha baru final setelah sesi ditutup?
- Bagaimana rules mencegah mahasiswa mengoreksi status?
- Apa perbedaan widget test, rules test, smoke test APK, E2E, dan uji pengguna?
- Apa yang perlu diubah sebelum rilis Play Store?
