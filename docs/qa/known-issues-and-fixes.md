# Masalah, Perbaikan, dan Risiko Tersisa

## Masalah yang ditemukan dan sudah diperbaiki

| ID | Temuan | Penyebab | Perbaikan | Verifikasi |
|---|---|---|---|---|
| FIX-01 | Tombol `Buat` pada kartu dashboard memaksa lebar tak terbatas saat render 390 px | Tema tombol global memakai `Size.fromHeight`, tidak cocok saat tombol menjadi child `Row` | Memberi `minimumSize` dan padding lokal yang terbatas | Capture test 10/10 lulus; dashboard diperiksa visual |
| FIX-02 | UI lama memungkinkan dosen membuat sesi tanpa kelas | Shell dosen masih menunjuk alur sesi lama | Shell diganti ke dashboard kelas, daftar kelas, dan rekap kelas; sesi lama dipindah ke arsip baca saja | Widget test dosen 3/3 dan regresi 73/73 lulus |
| FIX-03 | Progress bar pertemuan sebelumnya hanya referensi visual | Belum terhubung ke roster/attendance | Bar dihitung dari jumlah `Hadir / peserta snapshot` dan memakai gradien navy–biru yang disetujui | Capture 04 dan tes provider/rekap lulus |
| FIX-04 | Form kelas/pertemuan dapat menerima data wajib kosong tanpa feedback khusus | Validasi layar baru belum tersedia | Menambah validator untuk mata kuliah, kelas, semester, nomor pertemuan, dan judul | Widget test validasi lulus |
| FIX-05 | Runner Security Rules gagal menemukan Java | JBR Android Studio tidak ada di PATH shell | Menambahkan folder JBR ke PATH hanya untuk proses tes | Pengulangan 56/56 lulus |
| FIX-06 | Build release diblokir Application Control | `gen_snapshot.exe` pada SDK Flutter di AppData diblokir kebijakan Windows | Memakai SDK Flutter 3.47.1 kedua yang sudah ada dan diizinkan; keamanan Windows tidak diubah | APK release berhasil dan hash salinan cocok |

## Masalah atau pekerjaan yang masih terbuka

| ID | Status | Dampak | Tindakan yang diperlukan |
|---|---|---|---|
| OPEN-01 | Terbuka | Rules/schema kelas baru belum aktif di Firebase produksi; runtime kandidat belum dapat membuktikan alur kelas | Backup database/rules, review diff, lalu deploy secara eksplisit oleh pemilik proyek; ulang E2E |
| OPEN-02 | Terbuka | Belum ada bukti satu dosen + dua mahasiswa menyelesaikan seluruh matriks | Jalankan E2E-01–E2E-16 dan simpan bukti tanpa password |
| OPEN-03 | Terbuka | Belum ada umpan balik calon pengguna untuk redesign | Lakukan uji manusia memakai `user-test-template.md`; jangan mengisi data rekaan |
| OPEN-04 | Terbuka | APK release memakai debug signing key | Buat dan amankan release keystore sebelum distribusi publik/Play Store; jangan commit keystore/password |
| OPEN-05 | Terbuka | Belum diuji di perangkat fisik | Pasang kandidat pada minimal satu ponsel Android dan cek ukuran teks, keyboard, jaringan, dan restart |
| OPEN-06 | Batas scope | QR, GPS, biometrik, admin, ekspor, dan analitik lanjutan tidak tersedia | Tambahkan hanya bila ada kebutuhan baru; bukan syarat versi kandidat ini |

## Catatan kompatibilitas data lama

Sesi tanpa `classId` ditampilkan sebagai `Sesi Lama` dalam mode baca saja. Alur baru tidak mencoba membuka, menutup, atau mengoreksi sesi legacy. Strategi ini menjaga data lama tanpa memaksakan migrasi yang belum diverifikasi.
