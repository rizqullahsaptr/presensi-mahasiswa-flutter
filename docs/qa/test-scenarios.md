# Skenario Pengujian PresensiIN

Dokumen ini memisahkan pengujian otomatis, smoke test Android, dan pengujian manual multiakun. Status aktual dicatat di `test-results.md`.

## A. Pengujian otomatis Flutter

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| AUT-01 | Validasi model kelas, anggota, sesi, snapshot, dan rekap | Parsing, serialisasi, dan perhitungan sesuai kontrak |
| AUT-02 | Pembuatan dan penggabungan kelas | State loading/success/error terpisah; kode dinormalisasi; duplikasi tidak menambah kelas |
| AUT-03 | Reaktivasi anggota | Anggota nonaktif kembali aktif tanpa record ganda |
| AUT-04 | Pembuatan pertemuan | `classId`, nomor pertemuan, dan judul wajib valid |
| AUT-05 | Konflik sesi aktif | Satu kelas tidak dapat mempunyai dua sesi aktif |
| AUT-06 | Snapshot peserta | Hanya anggota aktif saat pembukaan yang masuk snapshot |
| AUT-07 | Presensi mahasiswa | Outsider, kode salah, sesi ditutup, dan duplikasi menghasilkan state berbeda |
| AUT-08 | Riwayat dan Alpha | Alpha diturunkan hanya untuk peserta sesi yang sudah ditutup |
| AUT-09 | Navigasi dua role | Shell dosen dan mahasiswa menampilkan tujuan sesuai role |
| AUT-10 | UI dosen | Tab Peserta/Pertemuan/Rekap, arsip baca saja, dan validasi form tersedia |
| AUT-11 | UI mahasiswa | Dashboard tanpa jam besar/status palsu, input kode, aktivitas terakhir, dan filter riwayat tersedia |
| AUT-12 | Render 390×844 | Layar utama tidak overflow dan screenshot sintetis dapat dibuat |

## B. Pengujian Security Rules lokal

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| SEC-01 | Kepemilikan kelas | Dosen hanya membuat/membaca/mengubah kelas miliknya |
| SEC-02 | Kode gabung | Exact lookup boleh; enumerasi parent ditolak; collision ditolak |
| SEC-03 | Keanggotaan | Mahasiswa hanya mengklaim dirinya dengan kode benar; identitas/role tidak dapat dipalsukan |
| SEC-04 | Aktivasi peserta | Hanya dosen pemilik kelas yang dapat menonaktifkan anggota |
| SEC-05 | Snapshot sesi | Mahasiswa tidak dapat memasukkan diri sendiri ke snapshot |
| SEC-06 | Presensi | Hanya peserta snapshot pada sesi aktif yang dapat menulis Hadir pertama |
| SEC-07 | Koreksi | Hanya dosen pemilik sesi dapat mengoreksi empat status |
| SEC-08 | Indeks aktif | Kode sesi dan `activeSessionId` tidak dapat direbut sesi/dosen lain |
| SEC-09 | Penutupan sesi | Klaim aktif dan indeks peserta dibersihkan secara atomik |
| SEC-10 | Kompatibilitas lama | 38 pengujian rules baseline tetap lulus |

## C. Smoke test Android kandidat

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| AND-01 | Instal APK kandidat dengan `adb install -r` | Instalasi sukses tanpa reset data aplikasi |
| AND-02 | Buka `MainActivity` | Activity menjadi `topResumedActivity` dan proses tetap hidup |
| AND-03 | Tunggu inisialisasi | Aplikasi melewati splash dan menampilkan UI role tersimpan/login |
| AND-04 | Backend kelas baru | Stream kelas dapat dibaca setelah rules/schema baru diterapkan |

## D. Matriks end-to-end manual multiakun

Gunakan satu akun dosen dan dua akun mahasiswa. Jangan menulis password ke dokumen, terminal, screenshot, atau repo.

| ID | Langkah ringkas | Hasil yang diharapkan |
|---|---|---|
| E2E-01 | Login dosen | Dashboard dosen terbuka |
| E2E-02 | Buat kelas | Kelas dan kode gabung enam karakter terbentuk |
| E2E-03 | Mahasiswa 1 bergabung dua kali | Percobaan kedua tidak membuat duplikasi |
| E2E-04 | Dosen nonaktifkan lalu mahasiswa reaktivasi | Status anggota berubah tanpa record baru |
| E2E-05 | Buat pertemuan dan buka sesi | Snapshot peserta dan kode sesi terbentuk |
| E2E-06 | Buka sesi kedua pada kelas sama | Ditolak karena konflik sesi aktif |
| E2E-07 | Mahasiswa 2 yang tidak masuk snapshot mencoba presensi | Ditolak sebagai bukan peserta sesi |
| E2E-08 | Mahasiswa 1 presensi pertama | Status Hadir tersimpan |
| E2E-09 | Mahasiswa 1 presensi kedua | Ditolak sebagai presensi ganda |
| E2E-10 | Tutup sesi lalu gunakan kode lama | Presensi ditolak karena sesi/kode tidak aktif |
| E2E-11 | Buka kembali sesi | Snapshot tetap stabil; peserta terlambat tidak otomatis masuk |
| E2E-12 | Dosen koreksi status | Status baru sama pada detail, riwayat, dan rekap |
| E2E-13 | Restart aplikasi | Kelas, sesi, dan riwayat tetap tersedia |
| E2E-14 | Putuskan jaringan | UI menampilkan error/timeout yang dapat dipulihkan |
| E2E-15 | Buka arsip sesi lama | Data terlihat tanpa tombol mutasi |
| E2E-16 | Logout dua role | Kembali ke login tanpa membocorkan data role sebelumnya |
