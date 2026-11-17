# Menjalankan emulator PresensiIN

Diperiksa 17 November 2026. Ini launcher lokal Windows untuk AVD Medium_Phone yang sudah terpasang, bukan installer atau APK release.

1. Klik dua kali Mulai-Emulator-PresensiIN.cmd.
2. Tunggu Android selesai boot. Launcher memakai GPU hardware, Vulkan dimatikan, tanpa memuat/menyimpan snapshot. Data aplikasi tetap berada di AVD; ini bukan wipe data.
3. Di Android Studio, pilih Medium Phone sebagai perangkat, lalu Run PresensiIN dari worktree presensiin-portfolio-redesign/presensi_mahasiswa, branch feat/presensiin-portfolio-redesign.

Untuk menyalakan emulator pada sesi berikutnya, gunakan launcher ini agar flag diagnostik ikut dipakai. Launcher memperbaiki hanya window.x, window.y, dan window.scale pada emulator-user.ini sebelum start. Pengaturan awal dicadangkan sekali ke emulator-user.ini.before-presensiin-window-fix; data Android tidak diubah. Setelan RAM pengguna tetap 2 GB. Quick Boot pada konfigurasi tidak dipakai launcher karena -no-snapshot memulai boot tanpa snapshot.

Jika proses qemu Android sudah berjalan, launcher tidak membuka emulator tambahan. Ini berlaku juga jika yang aktif adalah AVD lain: tutup normal perangkat yang tidak dipakai sebelum menjalankan launcher untuk Medium Phone. Jangan menjalankan dua emulator untuk alur pengujian ini.

## Pemeriksaan aktual

- Guard proses ganda dijalankan ketika emulator aktif; PID emulator tidak berubah.
- Emulator ditutup normal lewat ADB emu kill, lalu dibuka lewat launcher salinan folder kuliah. Proses baru memiliki argumen -avd Medium_Phone -gpu host -feature -Vulkan -no-snapshot dan sys.boot_completed bernilai 1.
- PresensiIN dibuka ulang pada emulator yang baru boot; akun Mahasiswa Demo 2 tetap login. Aktivitas terakhir dan filter Alpha tetap menampilkan Uji Alpha - 17 November.
- bukti-runtime/05-alpha-after-emulator-restart.png adalah screenshot Android aktual, bukan fixture atau render sintetis. Pembacaan hierarchy Android juga mengonfirmasi judul dan Alpha setelah restart.
- Pengujian cold start aplikasi terpisah sebelum restart emulator juga menunjukkan akun dan filter Alpha tetap tersedia.

Pada peluncuran ada Compatibility Warning: minimum RAM yang disarankan 16384 MiB, RAM yang dapat dipakai Windows 16107 MiB. Warning ditutup tanpa mengubah pengaturan atau menyembunyikan peringatan berikutnya. Ini tetap perlu dipertimbangkan ketika aplikasi lain banyak terbuka; launcher bukan jaminan bebas lag pada semua beban kerja. Mode Software sebelumnya memperberat sistem dan tidak dipakai launcher.

Pada uji awal sebelum perbaikan posisi, computer-use Windows gagal capture dengan window crop is outside captured monitor. Ini diselesaikan lewat pengaturan posisi/skala dan launcher yang diperbarui; screenshot Windows berikutnya berhasil menampilkan seluruh title bar, layar dan toolbar emulator. Pemeriksaan persistensi sebelumnya memakai ADB screenshot dan UI hierarchy.

## Status data uji

UJI PresensiIN mempunyai dua member aktif dan dua pertemuan tertutup. Pertemuan 1: M001 Hadir, M002 belum menjadi peserta saat sesi lama dibuat. Pertemuan 2: M001 Hadir, M002 Alpha. Rekap gabungan yang diperiksa pada pengujian sebelumnya: 67%, Hadir 2, Alpha 1, Izin/Sakit 0. Alpha ini sengaja dipertahankan sebagai hasil kasus tidak presensi.

Full Flutter suite setelah perbaikan riwayat: 96 lulus, analyzer bersih. Launcher dan uji persistensi dilakukan sesudahnya; kode Flutter tidak diubah lagi pada tahap ini. Build debug terbaru telah dipasang untuk verifikasi; APK release historis belum diperbarui. Tidak ada commit/push atau pengumpulan baru.

## Perbaikan posisi jendela, 17 November 2026

Emulator terbukti menulis ulang window.x=100, window.y=100 dan window.scale=-1 setelah ditutup normal. Mengubah file sekali tidak cukup. Launcher kini mengatur window.x=650, window.y=20 dan window.scale=0.300000 pada setiap start, sesudah guard proses aktif. File launcher versi sebelumnya dicadangkan dengan suffix backup; konfigurasi AVD awal juga dicadangkan. Pengujian: title bar berhasil diseret, penutupan normal mereproduksi reset skala, lalu launcher mengoreksinya dan screenshot Windows berhasil menangkap jendela utuh pada posisi x812/y25 di monitor saat ini. Ini penempatan yang diuji untuk layar pengguna sekarang; perpindahan ke monitor atau DPI lain bisa membutuhkan penyesuaian.

Warning rekomendasi RAM tetap ditampilkan oleh emulator bila berlaku; klik OK untuk melanjutkan. Tidak ada pengaturan keamanan, driver, ukuran RAM atau data aplikasi yang diubah pada revisi posisi ini.
