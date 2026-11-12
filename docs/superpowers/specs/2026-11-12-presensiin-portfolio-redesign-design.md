# PRD dan Desain Produk PresensiIN — UAS dan Portofolio

**Status:** Disetujui Putra pada 12 November 2026  
**Tanggal:** 12 November 2026  
**Target UAS:** Rabu, 18 November 2026  
**Platform:** Flutter Android, Firebase Authentication, Firebase Realtime Database

## 1. Ringkasan produk

PresensiIN adalah aplikasi presensi perkuliahan untuk dua peran: dosen dan mahasiswa. Versi baru mengubah aplikasi dari kumpulan sesi presensi global menjadi sistem berbasis kelas. Dosen mengelola kelas, peserta, pertemuan, dan rekap. Mahasiswa bergabung ke kelas satu kali, lalu melakukan presensi pada sesi yang sedang dibuka dan memantau riwayatnya sendiri.

Produk harus cukup stabil untuk UAS dan cukup matang untuk portofolio: masalah yang diselesaikan jelas, alur dua peran konsisten, data terlindungi oleh rules Firebase, antarmuka punya identitas visual sendiri, serta hasil pengujian dapat diperlihatkan.

## 2. Masalah versi saat ini

1. Sesi tidak terhubung ke kelas atau mata kuliah, sehingga data dosen cepat menjadi daftar panjang tanpa struktur.
2. Daftar kehadiran dosen mengambil seluruh akun mahasiswa di database, bukan peserta kelas tertentu.
3. Mahasiswa dapat mencari sesi hanya dengan kode, tetapi sistem belum membuktikan bahwa ia merupakan peserta kelas tersebut.
4. Riwayat sudah persisten, tetapi belum menyediakan rekap per kelas dan per pertemuan.
5. Navigasi dan visual masih terasa seperti aplikasi tugas dasar, belum menampilkan hierarki informasi yang kuat untuk portofolio.

## 3. Pengguna dan tujuan utama

### Dosen

- Membuat dan mengelola kelas miliknya.
- Membagikan kode bergabung kelas.
- Melihat peserta yang benar-benar terdaftar pada kelas.
- Membuat, membuka, dan menutup sesi pertemuan.
- Memantau serta mengoreksi status kehadiran.
- Melihat rekap kelas tanpa membuka setiap sesi satu per satu.

### Mahasiswa

- Bergabung ke kelas menggunakan kode kelas.
- Melihat kelas yang diikuti.
- Melakukan presensi pada sesi aktif menggunakan kode presensi yang berbeda dari kode kelas.
- Mendapatkan konfirmasi yang jelas dan tidak dapat presensi ganda.
- Melihat riwayat serta ringkasan kehadiran miliknya sendiri.

## 4. Tujuan, non-tujuan, dan anti-tujuan

### Tujuan rilis UAS

- Alur dosen dan mahasiswa dapat digunakan dari awal sampai akhir.
- Kelas menjadi pusat struktur data dan navigasi.
- Hak akses ditegakkan di Firebase Rules, bukan hanya disembunyikan di UI.
- Data versi lama tetap dipertahankan dan masih dapat dilihat sebagai arsip.
- UI ringkas, tenang, konsisten, dan mudah didemonstrasikan.
- Ada bukti pengujian fungsi, rules, widget, dan alur pengguna.

### Bukan target rilis ini

- GPS/geofencing, pengenalan wajah, QR scanner, notifikasi push, chat, dan manajemen tugas.
- Panel admin penuh.
- Pendaftaran akun publik atau reset password mandiri.
- Integrasi SIAKAD.
- Kehadiran offline dan sinkronisasi kompleks.
- Analitik prediktif atau grafik dekoratif tanpa kebutuhan nyata.

### Anti-tujuan

- Menyalin identitas visual aplikasi referensi secara mentah.
- Menambah banyak fitur yang hanya tampak di layar tetapi tidak aman atau tidak diuji.
- Menghapus atau me-reset data Firebase lama untuk mempermudah migrasi.
- Menampilkan angka dashboard yang dibuat-buat.

## 5. Pendekatan yang dipertimbangkan

### A. Poles UI versi lama

Hanya mengganti tema, ukuran komponen, dan navigasi. Risiko rendah dan cepat, tetapi masalah struktur kelas, peserta, dan rekap tetap ada. Nilai portofolionya terbatas.

### B. Pengembangan berbasis kelas secara bertahap — dipilih

Menambah kelas, keanggotaan, sesi yang terhubung ke kelas, dan rekap; lalu merombak UI di atas alur tersebut. Data lama dipertahankan sebagai arsip. Pendekatan ini memberi peningkatan produk yang nyata tanpa mengganti Firebase atau menulis ulang seluruh aplikasi.

### C. Tulis ulang total dan pindah backend

Arsitektur baru dapat lebih bersih, tetapi waktunya tidak sebanding dengan tenggat. Risiko regresi, konfigurasi, migrasi data, dan kegagalan build terlalu besar.

**Keputusan:** Pendekatan B, karena paling seimbang untuk UAS, portofolio, dan tenggat enam hari.

## 6. Ruang lingkup fitur rilis UAS

### 6.1 Autentikasi dan akun

- Tetap memakai Firebase Authentication email/password.
- Setelah login, aplikasi membaca profil `users/{uid}` dan mengarahkan berdasarkan role `dosen` atau `mahasiswa`.
- Akun tetap dipersiapkan di luar aplikasi untuk rilis ini. Registrasi publik tidak ditambahkan agar fokus pada produk presensi dan keamanan role.
- Profil dan tombol keluar dipindah ke menu avatar; keluar tidak lagi menghabiskan satu tab navigasi utama.

### 6.2 Kelas dosen

Dosen dapat membuat kelas dengan:

- nama mata kuliah;
- nama/label kelas, misalnya `H`;
- semester, misalnya `Ganjil 2026/2027`;
- deskripsi opsional;
- kode kelas enam karakter yang dibuat sistem;
- status aktif atau diarsipkan.

Dosen hanya dapat membaca dan mengubah kelas miliknya sendiri. Kode kelas dapat disalin untuk dibagikan kepada mahasiswa.

### 6.3 Keanggotaan kelas

- Mahasiswa memasukkan kode kelas satu kali untuk bergabung.
- Percobaan bergabung berulang tidak membuat data duplikat.
- Mahasiswa hanya melihat kelas yang diikutinya.
- Dosen melihat daftar peserta kelas beserta nama dan NIM.
- Dosen dapat mengeluarkan peserta dari kelas untuk pertemuan berikutnya. Catatan kehadiran lama peserta tersebut tetap dipertahankan.
- Peserta yang dikeluarkan disimpan sebagai membership nonaktif dan boleh bergabung kembali menggunakan kode kelas yang masih valid.
- Mahasiswa yang baru bergabung tidak otomatis dihitung pada sesi yang telah dibuka sebelumnya.

### 6.4 Pertemuan dan sesi presensi

- Sesi dibuat dari Detail Kelas, bukan dari daftar sesi global.
- Data sesi mencakup kelas, nomor pertemuan, judul/topik, informasi opsional, kode presensi, status, dan waktu buka/tutup.
- Kode presensi berbeda dari kode kelas.
- Saat sesi dibuka, sistem menyimpan snapshot peserta yang berhak mengikuti sesi tersebut.
- Satu kelas hanya boleh memiliki satu sesi aktif pada waktu yang sama.
- Hanya mahasiswa di snapshot peserta yang dapat melakukan presensi.
- Satu mahasiswa hanya dapat membuat satu catatan kehadiran per sesi.
- Dosen pemilik dapat menutup atau membuka kembali sesi, tetapi aplikasi memberi peringatan bila sesi yang sudah ditutup dibuka kembali. Pembukaan ulang tetap memakai snapshot peserta awal dan tidak memasukkan anggota baru.

### 6.5 Status kehadiran

- Status tersimpan: `Hadir`, `Izin`, `Sakit`, atau `Alpha`.
- Selama sesi aktif, peserta tanpa catatan ditampilkan sebagai `Belum presensi`.
- Setelah sesi ditutup, peserta snapshot tanpa catatan ditampilkan sebagai `Alpha` turunan.
- Dosen dapat mengoreksi status. Koreksi membuat catatan eksplisit sehingga muncul konsisten pada rekap dosen dan riwayat mahasiswa.
- Mahasiswa tidak dapat mengubah statusnya sendiri.

### 6.6 Riwayat dan rekap

Mahasiswa memperoleh:

- riwayat pertemuan miliknya;
- filter berdasarkan kelas dan status;
- ringkasan jumlah Hadir, Izin, Sakit, dan Alpha berdasarkan data nyata.

Dosen memperoleh:

- rekap satu sesi;
- rekap satu kelas untuk seluruh pertemuan;
- pencarian peserta berdasarkan nama atau NIM;
- jumlah dan persentase status yang dihitung dari peserta snapshot.

Ekspor CSV ditempatkan sebagai target tambahan. Fitur ini dikerjakan hanya jika alur inti dan pengujiannya sudah stabil.

## 7. Alur utama

### Alur dosen

1. Login sebagai dosen.
2. Membuat kelas `Mobile Programming — H`.
3. Menyalin kode kelas dan membagikannya.
4. Memastikan peserta sudah muncul di Detail Kelas.
5. Membuat Pertemuan 1 dan membuka sesi.
6. Membagikan kode presensi sesi.
7. Memantau peserta yang sudah dan belum presensi.
8. Menutup sesi.
9. Mengoreksi status bila diperlukan dan membuka rekap.

### Alur mahasiswa

1. Login sebagai mahasiswa.
2. Membuka tab Kelas dan memasukkan kode kelas.
3. Melihat kelas baru pada Kelas Saya.
4. Saat pertemuan berlangsung, memasukkan kode presensi di Beranda.
5. Membaca detail sesi lalu mengonfirmasi presensi.
6. Mendapat layar berhasil atau pesan sudah presensi.
7. Membuka Riwayat untuk melihat catatan yang persisten.

## 8. Struktur navigasi

### Mahasiswa

- **Beranda:** sapaan, sesi aktif yang relevan, input kode presensi, dan satu aktivitas presensi terakhir. Jam/tanggal besar dan ringkasan `Hadir/Izin/Alpha` tidak ditampilkan karena redundan atau ambigu.
- **Kelas:** Kelas Saya, tombol Gabung Kelas, Detail Kelas, daftar pertemuan.
- **Riwayat:** daftar, filter, dan ringkasan status kehadiran. Statistik status ditempatkan di sini, bukan sebagai tombol pada Beranda.
- **Avatar:** profil dan keluar.

### Dosen

- **Beranda:** sapaan, kelas aktif, sesi yang sedang aktif, pintasan buat kelas/sesi.
- **Kelas:** Kelas Saya, Detail Kelas, tab Pertemuan, Peserta, dan Rekap.
- **Rekap:** ringkasan lintas kelas yang datanya benar-benar tersedia.
- **Avatar:** profil dan keluar.

## 9. Arah visual

- Gaya mengambil inspirasi dari referensi pengguna: ruang putih/off-white, kartu bulat, hierarki tenang, dan bottom navigation berbentuk kapsul.
- Identitas PresensiIN tetap orisinal dengan warna utama navy kalem, bukan hijau dari referensi.
- Mockup visual yang disetujui tersimpan di `docs/assets/presensiin-ui-approved-2026-11-12.png` dan menjadi acuan geometri, hierarki, lengkungan, spacing, serta komposisi layar.
- Palet awal:
  - Navy utama `#18334F`;
  - Navy aksen `#244E73`;
  - Powder blue `#E8EFF6`;
  - Latar `#F7F8FA`;
  - Teks utama `#17212B`;
  - Hijau hanya untuk status berhasil/hadir;
  - Merah hanya untuk error/alpha/aksi destruktif.
- Ukuran judul dan kartu dipadatkan dari mockup kedua: heading utama sekitar 24 sp, judul bagian 16–18 sp, body 14 sp, radius kartu 18–22 dp, jarak horizontal 20 dp.
- Tombol utama minimal 48 dp untuk aksesibilitas.
- Setiap halaman memiliki satu aksi utama. Informasi sekunder tidak bersaing dengan input kode atau status sesi.
- Empty, loading, error, dan offline state dirancang, bukan hanya `CircularProgressIndicator` tanpa penjelasan.
- Aksen hijau tidak digunakan pada design system utama. Status aktif, progress, dan keberhasilan memakai variasi navy, medium blue, dan powder blue yang tetap dapat dibedakan melalui ikon serta teks.
- Fill progress memakai gradasi horizontal matte `#18334F` → `#3F6F96` → `#6EA5D0`; panjang fill tetap berasal dari data nyata dan track kosong tetap powder gray.
- Foto pada avatar mockup hanyalah placeholder visual; aplikasi memakai inisial pengguna kecuali aset profil yang sah benar-benar tersedia.
- Kontrol lingkaran konsentris di Beranda adalah tempat memasukkan kode dan memulai alur presensi. Komponen `Aktivitas terakhir` hanya membuka Riwayat dan tidak pernah mengirim atau mengubah status.

## 10. Model data yang diusulkan

Nama final dapat disesuaikan saat implementasi, tetapi hubungan datanya wajib dipertahankan.

```text
users/{uid}
  nama, email, identitas, role
  classIds/{classId}: true
  participantSessionIds/{sessionId}: true
  activeSessionIds/{sessionId}: true
  attendanceSessionIds/{sessionId}: true

classes/{classId}
  lecturerId, namaMataKuliah, labelKelas, semester
  deskripsi, joinCode, status, createdAt, updatedAt

classMembers/{classId}/{studentId}
  nama, identitas, joinedAt, status

classJoinCodes/{joinCode}: classId

sessions/{sessionId}
  classId, lecturerId, nomorPertemuan, judulSesi
  informasiPertemuan, kodePresensi, kodePresensiAktif
  status, waktuDibuat, waktuDibuka, waktuDitutup

sessionParticipants/{sessionId}/{studentId}
  nama, identitas, includedAt

activeSessionCodes/{attendanceCode}: sessionId

attendance/{sessionId}/{studentId}
  sessionId, studentId, status, waktuPresensi
  updatedBy, updatedAt
```

Indeks di bawah `users/{uid}`, `classJoinCodes`, dan `activeSessionCodes` bukan sumber kebenaran utama. Keanggotaan utama tetap `classMembers`, hak ikut sesi dibekukan di `sessionParticipants`, dan data kelas/sesi tetap divalidasi ketika indeks digunakan. `activeSessionIds` memungkinkan Beranda menampilkan sesi aktif yang memang boleh diikuti mahasiswa tanpa membuka seluruh koleksi sesi.

## 11. Aturan akses

- Semua akses mensyaratkan autentikasi dan profil role yang valid.
- Dosen hanya dapat membuat, membaca, dan mengubah kelas serta sesi miliknya.
- Dosen lain tidak dapat membaca daftar peserta, attendance, atau rekap kelas tersebut.
- Mahasiswa hanya dapat menulis membership miliknya melalui kode kelas yang valid.
- Mahasiswa tidak dapat menambahkan dirinya ke snapshot sesi.
- Mahasiswa hanya dapat membuat attendance `Hadir` miliknya sendiri ketika sesi aktif dan namanya ada di `sessionParticipants`.
- Mahasiswa tidak dapat menimpa attendance yang sudah ada.
- Dosen pemilik dapat mengoreksi status peserta yang ada pada snapshot sesi.
- Query kode kelas dan kode presensi harus exact-match serta diindeks.

Seluruh operasi rilis ini dijalankan langsung oleh aplikasi Flutter terhadap Realtime Database. Cloud Functions atau trusted backend baru tidak ditambahkan. Karena itu operasi multi-path, transaksi, indeks, dan rules harus dirancang agar tetap konsisten pada arsitektur client-to-database yang sudah digunakan proyek.

## 12. Kompatibilitas data lama

- Database utama tidak dihapus, di-reset, atau di-seed ulang.
- Sesi lama tanpa `classId` tetap dikenali sebagai `Sesi lama`.
- Dosen tetap dapat melihatnya dari bagian Arsip Sesi Lama dalam mode baca saja. Sesi lama tidak dapat dibuka kembali, menerima presensi baru, atau dikoreksi dari UI versi baru.
- Riwayat mahasiswa lama tetap dapat membaca `attendanceSessionIds` yang sudah ada.
- Fitur kelas baru hanya berlaku untuk data yang dibuat setelah pembaruan.
- Bila migrasi otomatis dibutuhkan, migrasi harus idempoten dan diuji pada salinan/emulator sebelum menyentuh database utama.

## 13. State dan pesan kesalahan

Produk wajib membedakan sedikitnya kondisi berikut:

- kode kelas tidak ditemukan;
- sudah menjadi peserta kelas;
- kelas diarsipkan;
- kode presensi tidak ditemukan;
- sesi belum dibuka atau sudah ditutup;
- mahasiswa bukan peserta sesi;
- sudah presensi;
- koneksi gagal atau timeout;
- data kosong;
- akses ditolak oleh rules;
- perubahan dosen gagal disimpan.

Pesan harus menyebut tindakan berikutnya, bukan hanya `Terjadi kesalahan`.

## 14. Kriteria penerimaan

1. Dosen dapat membuat kelas dan hanya melihat kelas miliknya.
2. Mahasiswa dapat bergabung dengan kode kelas yang valid tanpa duplikasi.
3. Mahasiswa lain yang tidak bergabung tidak dapat melakukan presensi walau mengetahui kode sesi.
4. Sesi baru selalu terkait satu kelas dan hanya dosen pemilik yang dapat mengubahnya.
5. Snapshot peserta dibuat ketika sesi dibuka.
6. Presensi kedua tidak membuat record tambahan atau menimpa waktu pertama.
7. Sesi tertutup menolak presensi baru.
8. Koreksi dosen tampil konsisten pada rekap dan riwayat mahasiswa.
9. Peserta tanpa catatan tampil `Belum presensi` saat aktif dan `Alpha` setelah ditutup.
10. Data kelas, sesi, membership, attendance, dan riwayat tetap ada setelah aplikasi dibuka ulang.
11. Sesi dan riwayat lama masih dapat dibaca.
12. Semua angka ringkasan berasal dari data Firebase nyata.
13. Layar utama tidak overflow pada emulator target dan tetap dapat digunakan saat keyboard terbuka.

## 15. Strategi pengujian

- **Unit test:** parsing model, validasi kode, status turunan, perhitungan rekap, idempotensi hasil service.
- **Widget test:** navigasi role, empty/loading/error state, form, dialog, keyboard, dan ukuran target sentuh.
- **Rules emulator test:** owner vs bukan owner, membership, outsider, sesi tertutup, presensi ganda, koreksi, dan akses data lama.
- **Integration/manual test:** satu dosen dan dua mahasiswa menjalankan alur kelas sampai rekap.
- **Regression test:** login, sesi lama, presensi lama, koreksi, riwayat persisten, dan build APK.
- **User test:** beberapa calon pengguna menjalankan skenario singkat; hasil hanya dicatat jika benar-benar dilakukan.

## 16. Urutan pengerjaan

1. Membuat salinan kerja/branch aman dan baseline test.
2. Menambah model kelas, membership, snapshot peserta, serta rules dan rules test.
3. Menghubungkan sesi baru ke kelas tanpa memutus data sesi lama.
4. Membuat alur dosen: kelas, peserta, sesi, rekap.
5. Membuat alur mahasiswa: gabung kelas, presensi, riwayat per kelas.
6. Menerapkan design system navy dan komponen UI bersama.
7. Menjalankan test, memperbaiki bug, membangun APK kandidat.
8. Mengambil bukti nyata untuk laporan, video, dan portofolio.

Jika waktu tertekan, urutan pemotongan fitur adalah: ekspor CSV, rekap lintas kelas, filter lanjutan. Kelas, membership aman, sesi, presensi, riwayat, dan rekap satu kelas tidak boleh dipotong.

## 17. Luaran

- Source code Flutter lengkap dan dapat dijelaskan.
- Firebase Rules beserta hasil pengujiannya.
- APK kandidat final.
- Dokumen skenario, kasus, dan hasil pengujian.
- Daftar bug dan perbaikan aktual.
- Screenshot UI final dan alur dua peran.
- Video demo singkat.
- README setup tanpa kredensial.
- Ringkasan studi kasus portofolio: masalah, keputusan desain, arsitektur, pengujian, dan hasil.

APK, source, rules dan bukti pengujian, dokumentasi teknis, README, screenshot, bahan presentasi, serta video demo pendek ditargetkan selesai sebelum tenggat UAS. Studi kasus portofolio yang lebih panjang boleh dipoles setelah paket UAS stabil, tanpa menahan pengumpulan UAS.

## 18. Keputusan minor yang dibuat dalam desain ini

- Rilis ini memakai akun yang sudah dipersiapkan; registrasi publik ditunda.
- Mahasiswa yang bergabung setelah sesi dibuka baru berlaku untuk sesi berikutnya.
- Satu kelas hanya memiliki satu sesi aktif dan pembukaan ulang mempertahankan snapshot awal.
- Arsip sesi lama bersifat baca saja pada UI baru.
- Membership yang dikeluarkan dinonaktifkan dan dapat diaktifkan kembali melalui kode kelas.
- Cloud Functions tidak ditambahkan pada rilis UAS; arsitektur tetap Flutter + Realtime Database.
- `Alpha` sebelum koreksi dapat dihitung dari snapshot, sehingga tidak perlu menulis massal ke database saat sesi ditutup.
- Ekspor CSV bersifat tambahan, bukan bagian kritis.
- UI tidak menampilkan fitur task management dari referensi karena tidak relevan dengan masalah presensi.

