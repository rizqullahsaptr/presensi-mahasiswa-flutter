# Master prompt — lanjutkan PresensiIN di sesi baru

Disusun 15 November 2026 WIB dari source lokal, hasil alat, dan screenshot runtime yang dikirim Putra. Ini handoff pekerjaan aktif, bukan laporan akademik atau bukti seluruh aplikasi sudah final. Baca utuh sebelum menentukan langkah. Kondisi runtime perlu diperiksa kembali; jangan menganggap snapshot di sini sebagai keadaan live selamanya.

## 1. Pengguna dan cara bekerja

Kamu melanjutkan kerja bersama Muhammad Rizqullah Saputra (Putra), NIM 240605110102, Teknik Informatika UIN Maulana Malik Ibrahim Malang. Gunakan bahasa Indonesia santai gua/lu, jelas dan praktis. Pengguna ingin memahami aplikasi untuk demo, UAS, dan portofolio.

Baca instruksi proyek/AGENTS.md yang berlaku dan konteks pribadi lengkap:
`C:/Users/Rizqullah Saputra/Documents/Codex/Personalisasi-Putra/KONTEKS-KULIAH-PUTRA-UNTUK-CODEX.md`.

Konteks pribadi berisi sejarah proyek. Instruksi terbaru menang: **pengguna tidak memakai laporan lagi pada pekerjaan redesign ini**. Jangan membuat ulang Word/PDF/presentasi atau menyelesaikan semua tugas kuliah lama. Saat ini kita menguji aplikasi secara manual bersama pengguna, sambil memperbaiki UI/bug yang ditemukan.

Jangan mengarang tes, responden, screenshot, persetujuan, deployment, atau pengumpulan. Bedakan fixture sintetis, tes otomatis, dan bukti runtime dari pengguna. Jangan mencetak password/token/kunci. Jangan reset/seed database utama, menghapus file/toolchain, mengubah konfigurasi tanpa kebutuhan jelas/backup, atau push/merge/publikasi tanpa permintaan. Jangan spawn subagen kecuali diizinkan instruksi yang berlaku atau diminta pengguna.

## 2. Source yang benar dan status Git

Kerjakan worktree ini:

```text
C:\Users\Rizqullah Saputra\.codex\worktrees\presensiin-portfolio-redesign\presensi_mahasiswa
```

Branch: `feat/presensiin-portfolio-redesign`.

Commit implementasi terbaru saat diperiksa: `e31cdf5` — tombol Profil yang lebih jelas. Working tree bersih sebelum penulisan handoff ini. Verifikasi `git status` dan log lagi pada sesi baru. Jangan tanpa sengaja mengedit checkout kuliah lama atau menjalankan APK lama lalu menyimpulkan perubahan source gagal.

Riwayat perubahan penting terbaru:

| Commit | Isi |
|---|---|
| `f546693` | Provider dosen dipertahankan ketika navigasi ke detail kelas/rekap/arsip |
| `28eae20` | Mahasiswa memperoleh membership sebelum membaca detail kelas yang terlindungi |
| `898a27c` | Snapshot peserta ditulis melalui child path sesuai rules |
| `3e32ad7` | Kontras latar/kartu, sudut menu, dan efek tekan tab |
| `d4576bd` | Menu status lebih compact dan sejajar tombol pemicu |
| `e31cdf5` | Tombol Profil navy, ikon orang, label, chevron, identitas akun dan logout |

Tidak ada push/merge baru pada pekerjaan ini. Source dasar proyek kuliah berada di `C:\Users\Rizqullah Saputra\Documents\KULIAH SEM 5\05_Mobile_Programming\presensi_mahasiswa`; itu **bukan** checkout utama untuk melanjutkan redesign.

## 3. Produk, PRD, dan desain yang disepakati

PresensiIN memakai Flutter, Provider, Firebase Authentication, dan **Firebase Realtime Database**, bukan Firestore. Dua peran: dosen dan mahasiswa. Fitur redesign mencakup kelas, kode gabung, membership aktif/nonaktif, pertemuan/sesi terkait kelas, satu sesi aktif per kelas, snapshot peserta, presensi berkode, pencegahan presensi ganda, koreksi Hadir/Izin/Sakit/Alpha, riwayat, rekap dan arsip sesi lama baca saja.

Baca:

- `DESIGN.md` — aturan visual terbaru; revisi pengguna di sesi ini sudah dicatat.
- `docs/assets/presensiin-ui-approved-2026-11-12.png` — komposisi prototype pilihan pengguna.
- `docs/superpowers/specs/2026-11-12-presensiin-portfolio-redesign-design.md` — PRD/desain produk.
- `docs/superpowers/plans/2026-11-12-presensiin-portfolio-redesign.md` — rencana historis; jangan menganggap checklist lama membuktikan semua runtime sudah lulus.

Preferensi UI saat ini:

- Soft navy, ringkas, mengikuti referensi pengguna. Tidak menambah dashboard generik atau fitur baru karena referensi gambar.
- Navy `#18334F`, accent `#244E73`; progress gradient `#18334F → #3F6F96 → #6EA5D0` berdasarkan data nyata.
- Revisi 15 November: latar `#E9EEF5`, kartu putih ke `#F7F9FD`, border biru abu agar permukaan tidak menyatu.
- Radius kartu 18 dp; tombol utama/nav pill; lingkaran berlapis untuk presensi. Efek tekan mengikuti radius dan di-clip.
- Tidak ada jam/tanggal besar di dashboard. Bagian bawah menampilkan aktivitas terakhir, bukan counter status yang ambigu.
- Tiga tab dosen Peserta/Pertemuan/Rekap. Kalender memfilter **tanggal pembuatan sesi**, bukan jadwal resmi kuliah; label ini harus dipertahankan.
- Menu koreksi status memakai `MenuAnchor`, lebar 128 dp, `crossAxisUnconstrained: false`, alignment bottomRight dan offset (-128, 4), sehingga sisi kanan sejajar tombol serta tidak mepet layar. Pilihan membulat dan tinggi sentuh 48 dp; pilihan aktif memakai centang.
- Pemicu akun di dosen/mahasiswa memakai komponen bersama `AccountMenuButton`: ikon orang putih, teks Profil, chevron, latar navy. Menu berisi nama akun dan Keluar dengan ikon logout. Keluar tetap meminta konfirmasi. Ini menu akun, belum ada halaman edit profil baru.

Perubahan kontras dan menu status sudah ditunjukkan pada runtime Android oleh screenshot pengguna. Tombol Profil terbaru juga sudah terlihat di screenshot dosen dan mahasiswa. Jangan menyatakan UI identik piksel dengan prototype atau aksesibilitas seluruh layar sudah diaudit.

## 4. Bug yang sudah diperbaiki — jangan kembalikan

### Provider hilang saat membuka detail/rekap

Provider role berada di bawah Navigator. Route baru sebelumnya kehilangan `LecturerClassProvider`, memunculkan layar merah `_ParticipantsTab`.

`LecturerClassDetailScreen.route(...)` menangkap class/session providers dari context pemanggil dan memasangnya lewat `ChangeNotifierProvider.value` pada route baru. Pemanggil daftar kelas/dashboard/rekap sudah diarahkan ke helper. Arsip punya helper serupa. Tes regresi menyimulasikan provider **di dalam MaterialApp.home**, sesuai scope sebenarnya. Jangan sekadar memindahkan semua provider ke global atau terus menyuruh hot reload jika bug scope muncul lagi.

### Gagal gabung kelas

Rules menolak pembacaan detail kelas sebelum menjadi anggota. `ClassService.joinClass` kini lookup `classJoinCodes`, memeriksa membership sendiri, menulis membership/index secara atomic, baru akses detail ketika diizinkan. Reaktivasi mempertahankan joinedAt. UI membedakan permission denied dari gangguan koneksi.

### Gagal membuka sesi

Log nyata menunjukkan `setValue at /sessionParticipants/... failed: Permission denied`. Rules memberi write pada child peserta, bukan parent roster. `SessionService.openClassSession` sekarang memakai `participantRef.update(Map<String, Object?>.from(participantData))`, bukan `.set(participantData)`. Rules tidak dilonggarkan. Tes rules membuktikan parent set ditolak dan update child sah.

## 5. Hasil tes otomatis dan keterbatasannya

Hasil yang benar-benar dijalankan pada sesi sebelumnya:

- Sebelum tiga revisi UI terakhir: full Flutter suite **88 lulus**; Security Rules emulator **59 lulus**; analyzer bersih.
- Setelah `e31cdf5`: tes terarah `ui_capture_test.dart`, `lecturer_flow_widget_test.dart`, `student_flow_widget_test.dart` **29 lulus**, analyzer bersih.
- Menu status compact diperiksa render, batas layar/sejajar tombol, serta pemilihan Izin meneruskan request koreksi yang tepat ke fake provider/repository.
- Menu akun kedua peran diperiksa sampai dialog konfirmasi Keluar dan pembatalan; tes ini tidak logout akun Firebase nyata.

Jangan menyebut full suite 88 dijalankan ulang setelah semua revisi UI terbaru. Angka total suite terbaru belum dihitung ulang. Jangan menjalankan ulang semua rules untuk perubahan kosmetik tanpa alasan baru.

`test/ui_capture_test.dart` merender widget produksi dengan **data sintetis**, bukan hasil Firebase live. `deliverables/screenshots/01-...20-...png` adalah hasil render fixture. Tambahan terbaru: 17 menu status, 18 efek tekan tab, 19 menu Profil dosen, 20 menu Profil mahasiswa. Jangan memakai screenshot ini sebagai bukti calon pengguna atau backend.

## 6. Pengujian manual yang sedang berjalan

Pengguna menjalankan aplikasi lewat Android Studio pada Medium Phone API 37. Jangan mengambil alih GUI atau mengubah data diam-diam; saat ini alurnya pengguna melakukan langkah, lalu mengirim screenshot.

Data **khusus pengujian aplikasi**, bukan presensi kuliah sungguhan:

| Item | Nilai |
|---|---|
| Kelas | UJI PresensiIN |
| Label | TEST |
| Semester | Ganjil 2026/2027 |
| Deskripsi | Pengujian aplikasi, bukan presensi kuliah |
| Kode gabung kelas | G9TUXG |
| Pertemuan | Pertemuan 1 |
| Judul sesi | Uji presensi |
| Kode presensi terakhir sebelum ditutup | TL9DGV |
| Peserta yang terlihat | Mahasiswa Demo 1 / M001 |

**G9TUXG adalah kode gabung kelas. TL9DGV adalah kode presensi sesi.** Pengguna pernah tertukar; jelaskan singkat dan jangan meminta kode gabung dimasukkan ke presensi Beranda.

Urutan yang didukung screenshot pengguna:

1. Dosen membuat kelas, kode G9TUXG tampil.
2. Mahasiswa berhasil bergabung setelah perbaikan membership.
3. Dosen membuat Pertemuan 1 dan membuka sesi. Badge aktif, kode TL9DGV, awal **0/1 hadir** (nol sudah hadir dari satu peserta).
4. Mahasiswa melakukan presensi: halaman Presensi Berhasil, riwayat Uji presensi berstatus Hadir.
5. Mencoba kembali menampilkan sudah melakukan presensi, bukan membuat catatan baru.
6. Sisi dosen tampil **1/1 hadir** dan progress penuh.
7. Pengguna dipandu menutup sesi, kemudian memasukkan kode lama dari mahasiswa. Screenshot menunjukkan Kode Tidak Ditemukan dan aktivitas Hadir tetap ada. Teks input/kode yang persis dimasukkan tidak terlihat pada screenshot hasil, jadi jangan menghapus keterbatasan bukti ini. Penutupan konsisten dengan rekap yang selanjutnya berhasil, tetapi jangan mengaku ada screenshot setiap langkah.
8. **Screenshot terakhir:** login dosen, kelas UJI PresensiIN, tab Rekap menunjukkan **100%, Hadir 1, Izin 0, Sakit 0, Alpha 0**. Ini terverifikasi secara visual.

Source screenshot terakhir yang diberikan pengguna (file temp, mungkin perlu dicek keberadaannya):
`C:/Users/RIZQUL~1/AppData/Local/Temp/codex-clipboard-4ef17d88-ddb3-4228-9894-041e16b42c5d.png`.

## 7. Titik lanjut persis — PRIORITAS SESI BARU

**Jangan mengulang pembuatan kelas/login/tes yang sudah selesai.** Langkah terakhir baru diberikan kepada pengguna dan **belum ada hasil koreksi yang dikirim**:

1. Dari dosen: Pertemuan → panah ↗ Pertemuan 1 → ubah status Mahasiswa Demo 1 dari **Hadir menjadi Izin** di kelas uji.
2. Tutup panel dan buka Rekap lagi. Ekspektasi **Hadir 0, Izin 1, Sakit 0, Alpha 0, tingkat kehadiran 0%**.
3. Login mahasiswa dan cek riwayat Uji presensi menjadi Izin; filter Izin harus memuat catatan itu.
4. Setelah konsistensi terbukti, kembalikan status ke **Hadir** lewat dosen, lalu cek rekap/riwayat kembali. Jangan meninggalkan koreksi uji tanpa menjelaskan status akhirnya.

Rumus source `AttendanceSummary.attendanceRate`: total = Hadir + Izin + Sakit + Alpha; rate = total == 0 ? 0 : Hadir * 100 / total. Izin bukan Hadir. Rekap menghitung sesi yang sudah ditutup.

Saat memulai sesi baru, beri arahan singkat melanjutkan tes koreksi itu, kecuali pengguna sudah mengirim hasil baru atau mengganti prioritas. Jangan mengklaim koreksi backend sudah lulus hanya karena widget test callback lulus.

Jika rekap tampak tidak berubah, periksa loading/refetch terlebih dahulu: `ClassRecapScreen` saat ini memakai FutureBuilder/getClassSummary, bukan stream. Jangan langsung menyimpulkan database gagal atau menambah fitur baru. Bila ada bug, baca source/log yang relevan, perbaiki akar masalah, uji secukupnya, kemudian pandu retry.

Setelah koreksi dan pemulihan status: cek persistensi restart, kasus belum hadir/Alpha pada sesi tertutup, akses mahasiswa di luar kelas bila akun uji tersedia, serta walkthrough akhir. Jangan menganggap semuanya wajib selesai dengan data/akun buatan tanpa izin. APK source terbaru belum dibangun; lakukan build kandidat baru setelah pengujian dan revisi stabil jika pengguna meminta lanjut finalisasi. Daftar ini belum status lulus.

## 8. Berkas source untuk investigasi

- `lib/widgets/account_menu_button.dart` — pemicu akun/logout.
- `lib/theme/app_tokens.dart`, `app_theme.dart`, `lib/widgets/soft_card.dart`, `floating_nav_bar.dart` — visual bersama.
- `lib/screens/dosen/lecturer_dashboard_screen.dart` — dashboard dosen yang dipakai shell. `dashboard_dosen_screen.dart` adalah layar lama; jangan salah memperbaiki hanya layar lama.
- `lib/screens/dosen/class_detail_screen.dart` — route providers, Peserta/Pertemuan, roster/koreksi, Buka/Tutup Sesi.
- `lib/screens/dosen/class_recap_screen.dart` — rekap.
- `lib/screens/mahasiswa/dashboard_mahasiswa_screen.dart`, `riwayat_screen.dart`, `class_list_screen.dart` — alur mahasiswa.
- `lib/services/class_service.dart`, `session_service.dart`, `session_repository.dart` — membership/presensi dan kontrak data.
- `lib/providers/class_provider.dart`, `session_provider.dart` — state.
- `database.rules.json`, `test_rules/class_rules.test.js` — aturan akses dan pengujiannya.

Dokumen QA/release di docs masih memuat baseline 12 November. Jangan mengira isinya otomatis sudah sinkron dengan semua tes manual terbaru. Handoff ini mencatat bukti sesi terbaru tanpa membuat laporan akademik baru.

## 9. Perkakas dan perintah

PowerShell Windows. SDK Android `C:\Android\Sdk`; Java JBR Android Studio `C:\Program Files\Android\Android Studio\jbr\bin`.

SDK Flutter alternatif yang telah berhasil untuk build/test:
`C:\Users\Rizqullah Saputra\Documents\Codex\SDKs\flutter\bin\flutter.bat`.

Flutter pada PATH juga ada di AppData/Local/Android/flutter. Build release dari SDK AppData pernah diblokir Windows Application Control pada gen_snapshot; gunakan SDK alternatif yang sudah ada, jangan mematikan keamanan atau menghapus toolchain. `android/local.properties` bersifat lokal/ignored dan dapat disesuaikan otomatis oleh CLI Flutter yang dipakai.

Contoh tes terarah (dari root worktree):

```powershell
& 'C:\Users\Rizqullah Saputra\Documents\Codex\SDKs\flutter\bin\flutter.bat' test test/ui_capture_test.dart test/lecturer_flow_widget_test.dart test/student_flow_widget_test.dart --no-pub --reporter expanded
& 'C:\Users\Rizqullah Saputra\Documents\Codex\SDKs\flutter\bin\flutter.bat' analyze --no-pub
```

Rules lokal bila memang perlu: di folder `test_rules`, tambahkan JBR/bin ke PATH untuk proses itu lalu `npm test`. Runner memakai database emulator lokal port 9000. Jangan menjalankan perintah deploy sebagai pengganti tes lokal.

Android Studio: Hot Restart dari panel Run; alternatif Stop merah lalu Run hijau. Hot reload pernah mempertahankan route/state lama sehingga layar merah tampak belum diperbaiki; Stop→Run sudah menyelesaikan kasus tersebut. Tidak perlu cold boot/wipe data untuk revisi UI biasa.

## 10. APK dan batas status final

`deliverables/PresensiIN-UAS-candidate.apk` adalah **kandidat historis sebelum revisi UI dan bugfix terbaru**, bukan build e31cdf5. Kandidat release historis 52.953.670 byte, SHA256 `0B1F63D0F971490E135879307104E0B9D622ACFA788072229B2F0614997A46CA`, masih ditandatangani Android Debug, bukan release Play Store.

Output historis tersalin di folder kuliah `output_portfolio_redesign_2026-11-12`. Jangan memberikan file lama sebagai APK final terbaru atau menimpa paket/versi lama tanpa penamaan jelas. Pada titik handoff ini aplikasi sedang diuji melalui source/Flutter run, belum ada klaim seluruh E2E, perangkat fisik, uji calon pengguna, portofolio siap publikasi, atau pengumpulan UAS selesai.

**Tindakan pertama:** lanjutkan tes koreksi Hadir → Izin pada kelas uji dari kondisi terakhir dosen/tab Rekap, lalu tunggu bukti pengguna. Jangan mengulang redesign dari nol.

## Pembaruan sesi lanjutan — revisi kontras 15 November 2026

Sumber: screenshot runtime Putra pada sesi lanjutan. Roster Izin dan rekap 0% (Hadir 0, Izin 1, Sakit/Alpha 0) sudah terlihat; screenshot roster berikutnya menunjukkan Hadir kembali. Riwayat mahasiswa saat Izin dan rekap sesudah kembali Hadir belum diperiksa. Pengguna kemudian menjeda pengujian untuk meminta revisi kontras tombol + Buat, ikon form, dan kolom input.

Source pada branch yang sama kini memakai tombol + Buat navy/putih, SoftIconBadge gradasi navy/ikon putih, dan input bersama putih dengan border #8296AB serta label navy. DESIGN.md diselaraskan. Tidak mengubah data Firebase. Verifikasi sesi ini: 30 tes terarah lulus (ui_capture, lecturer_flow_widget, student_flow_widget); analyzer tidak menemukan masalah; diff check lulus. Render sintetis form, daftar kelas, dan login diperiksa visual. Capture baru 21-lecturer-classes.png; render ini bukan data atau screenshot backend live.

Langkah terdekat: Putra melakukan Hot Restart dan mengirim tampilan daftar kelas/form terbaru untuk menilai kontras runtime. Sesudah revisi visual diterima, lanjutkan uji riwayat saat Izin, kemudian pulihkan Hadir dan periksa rekap/riwayat kedua peran. Jangan menganggap seluruh alur koreksi selesai. Perubahan sesi lanjutan belum di-commit pada saat catatan ini ditulis; tidak ada push atau build APK baru.

## Pembaruan 17 November 2026 — emulator dan login tiga akun uji

Sumber: pemeriksaan sistem/log oleh agen, screenshot Putra, serta pengujian UI langsung memakai computer-use pada aplikasi Android live. Kredensial disampaikan Putra untuk pengujian login satu per satu; password tidak disimpan di catatan/repo.

Emulator lama mengalami System UI ANR berulang, aplikasi sistem lain ANR, crash qemu dengan EXCEPTION_ACCESS_VIOLATION_WRITE, dan error import memori OpenGL. Percobaan RAM 4 GB dan Graphics Software tidak menyelesaikan masalah; pengguna melaporkan seluruh laptop ikut tidak responsif. Agen menghentikan hanya qemu yang path-nya diverifikasi. Putra kemudian mengembalikan RAM 2 GB dan Quick Boot. Host terbaca i5-12450HX, RAM 15,7 GB, RTX 3050 6 GB dan Intel UHD; WHPX usable, bukan bukti virtualisasi mati meskipun satu properti CIM menampilkan false. Image API 37 revision 7, emulator 37.2.12. Jangan klaim kekurangan RAM host atau image usang sebagai akar masalah pasti.

Percobaan berikutnya menjalankan AVD yang sama dengan GPU hardware, Vulkan dimatikan dan tanpa snapshot: C:\Android\Sdk\emulator\emulator.exe -avd Medium_Phone -gpu host -feature -Vulkan -no-snapshot. Boot selesai 33,9 detik; log menunjukkan renderer NVIDIA. Putra mengonfirmasi masih lancar dan agen berhasil melakukan navigasi/login tiga akun. Ini hasil sesi berjalan, belum bukti stabil jangka panjang. Flag percobaan belum dipersistenkan untuk peluncuran Device Manager berikutnya. Jangan menganggap Graphics pada config.ini telah berubah ke host; CLI mengoverride konfigurasi hanya untuk proses tersebut. Tidak wipe/reset/hapus AVD atau update driver/security Windows. Jendela standalone sempat keluar batas atas layar; diposisikan ulang lewat Alt+Space, M. Android Studio juga pernah mencatat freeze UI 12,9 detik; dump menunjukkan penantian permit UI dan akses file saat pengecekan SDK Flutter, belum akar sebab akhir.

Pengujian akun secara berurutan oleh agen pada 17 November:
- Dosen: login berhasil, role dosen, kelas UJI PresensiIN tampil; Peserta satu aktif Mahasiswa Demo 1/M001. Rekap terverifikasi 100%, Hadir 1, Izin/Sakit/Alpha 0. Menu Profil menunjukkan Dosen Demo; keluar lewat dialog berhasil.
- Mahasiswa 1: login berhasil; Uji presensi tampil Hadir di riwayat Semua dan filter Hadir; filter Izin menampilkan Tidak ada riwayat untuk status ini. Kelas UJI PresensiIN menunjukkan 1 dari 1 hadir, dan Aktivitas terakhir Hadir. Profil menunjukkan Mahasiswa Demo 1. Logout lewat dialog berhasil. Ini melengkapi bukti pemulihan Izin ke Hadir bersama rekap dosen. Riwayat lama mahasiswa 1 tetap terlihat dan tidak diubah.
- Mahasiswa 2: login berhasil; Kelas Saya menampilkan Belum ada kelas. Riwayat Semua menampilkan tiga catatan historis: UJI KEGUNAAN AHMAD (Hadir), Mobile Programming - Pertemuan 5 (Izin), Pemrograman Web - Pertemuan 6 (Hadir). Filter Izin menunjukkan satu catatan Izin dan filter Hadir dua catatan Hadir. Catatan Uji presensi mahasiswa 1 tidak tampak pada ketiga catatan yang ditampilkan. Ini pemeriksaan tampilan per akun, bukan bukti penolakan akses langsung backend atau E2E bergabung/presensi mahasiswa 2.

Status akhir: akun mahasiswa 2 masih login pada Riwayat/filter Hadir. Presensi UJI PresensiIN tetap Hadir. Agen tidak membuat kelas/sesi/membership/presensi atau melakukan koreksi baru pada pengujian tiga akun ini. Tidak menjalankan ulang suite otomatis, build APK, commit, atau push. Langkah lanjutan potensial: menyimpan launcher emulator terverifikasi jika diminta, menguji persistensi dan kasus Alpha dengan sesi uji yang direncanakan; jangan menganggap pengujian keamanan langsung atau seluruh E2E sudah lulus.

## Pembaruan 17 November 2026 — late join, sesi kedua, dan perbaikan riwayat Alpha

Sumber: persetujuan Putra melalui pesan lanjut setelah penjelasan perubahan data uji, lalu agen mengoperasikan aplikasi Android live lewat computer-use.

Hasil runtime yang benar-benar diperiksa:
1. Mahasiswa Demo 2/M002 bergabung ke UJI PresensiIN dengan kode kelas yang sudah ada. Kartu kelas awalnya Belum ada riwayat pertemuan. Dosen melihat dua peserta aktif. Rekap Pertemuan 1 tetap 100%, Hadir 1/Alpha 0: peserta baru tidak ditambahkan ke snapshot lama.
2. Agen membuat Pertemuan 2 berjudul Uji Alpha - 17 November dengan keterangan pengujian aplikasi, bukan presensi kuliah; M001 hadir, M002 tidak presensi. Sesi dibuka, kode uji TAPAQ8 tampil dan snapshot 0/2 hadir. Mahasiswa 1 memasukkan kode tersebut, membuka detail sesi, dan menekan Presensi Sekarang; Presensi Berhasil tampil. Dosen kemudian melihat 1/2 hadir.
3. Sesi kedua ditutup. Panel dosen menunjukkan M001 Hadir dan M002 Alpha. Rekap gabungan dua sesi menjadi 67%, Hadir 2, Izin 0, Sakit 0, Alpha 1. Ini benar: dua kehadiran dari tiga slot peserta-sesi; Pertemuan 1 tetap hanya satu peserta.
4. Ditemukan bug runtime: riwayat/filter Alpha mahasiswa 2 tetap kosong setelah refresh/login ulang. Akar masalah: MahasiswaProvider dan RiwayatScreen menggunakan getRiwayatMahasiswa lama yang membaca hanya attendanceSessionIds dan mewajibkan attendance record, sementara Alpha karena tidak hadir diturunkan dari snapshot peserta dan tidak memiliki record presensi.
5. Source diperbaiki: getRiwayatMahasiswa sekarang meneruskan ke getStudentHistory yang menggabungkan participantSessionIds dan attendanceSessionIds, deduplikasi sessionId, mempertahankan catatan legacy, dan mengurutkan menurut tanggal pembuatan sesi seperti jalur history redesign. Riwayat dan aktivitas terakhir menangani attendance null melalui resolveDisplayStatus: sesi aktif Belum presensi, sesi tertutup Alpha. Timestamp tanpa record diberi label Sesi ditutup/Sesi dibuka, bukan diklaim waktu presensi. Tidak menulis record Alpha fiktif dan tidak mengubah Security Rules.
6. Tiga tes regresi baru di student_history_integration_test.dart dijalankan sebelum perbaikan dan gagal karena Alpha/sesi aktif hilang serta aktivitas terakhir salah. Setelah perbaikan ketiganya lulus. Full suite awal menemukan satu assertion unit_test.dart yang mengunci urutan read index; diselaraskan agar memeriksa kedua indeks serta pembacaan sesi/catatan. Full Flutter suite terbaru 96/96 lulus, analyzer bersih, git diff --check lulus. Tidak menjalankan rules emulator karena rules/database write tidak berubah pada perbaikan ini.
7. Kontrol GUI Android Studio timeout; percobaan flutter attach tidak mendapat koneksi dan dihentikan. Source terbaru dijalankan lewat Flutter SDK alternatif dengan flutter run --debug --no-pub -d emulator-5554. Build app-debug.apk dan install pada emulator yang sama berhasil. Tidak membuat APK release baru atau mengganti deliverable release historis.
8. Runtime sesudah build: akun mahasiswa 2 tetap login; aktivitas terakhir Uji Alpha - 17 November/Alpha; Riwayat Semua dan filter Alpha memuat catatan tersebut dengan label Sesi ditutup dan waktu penutupan aktual. Riwayat lama tetap tampil. Kelas Saya menunjukkan 0 dari 1 hadir, sehingga Pertemuan 1 sebelum bergabung tidak dihitung untuk mahasiswa 2.

Status akhir data uji: dua member aktif, dua pertemuan tertutup, M001 Hadir pada keduanya, M002 Alpha pada Pertemuan 2 saja. Jangan mengembalikan Alpha uji menjadi Hadir tanpa alasan/permintaan, karena ini hasil kasus belum hadir yang disengaja. Akun mahasiswa 2 berada di Kelas Saya pada akhir pemeriksaan. Emulator tetap menggunakan proses percobaan hardware GPU/Vulkan off; launcher permanen belum dibuat. Tidak ada commit/push, reset, penghapusan data, atau pengumpulan. Suite 96 membuktikan tes otomatis saat ini, bukan seluruh E2E/keamanan/perangkat fisik sudah lulus.

## Pembaruan 17 November 2026 — persistensi dan launcher emulator

Atas permintaan Putra LANJUT LU KERJAIN, agen melakukan pekerjaan langsung. PresensiIN di-force-stop lewat ADB lalu MainActivity dibuka kembali (COLD, Status ok): mahasiswa 2 tetap login, aktivitas terakhir dan Riwayat/filter Alpha memuat Uji Alpha - 17 November. Kemudian dibuat deliverables/emulator/Mulai-Emulator-PresensiIN.cmd dengan pemeriksaan proses qemu agar tidak membuka emulator ganda; guard diuji pada emulator aktif, PID tetap sama.

Launcher disalin hash-identik ke folder kuliah output_portfolio_redesign_2026-11-17. Emulator lalu ditutup normal melalui adb emu kill dan dibuka lewat launcher dari salinan folder kuliah. Proses baru terbaca -avd Medium_Phone -gpu host -feature -Vulkan -no-snapshot, boot flag bernilai 1. PresensiIN dibuka kembali; screenshot dan UI hierarchy Android mengonfirmasi akun mahasiswa 2, Uji Alpha, dan filter Alpha setelah restart emulator. Bukti screenshot Android aktual (bukan fixture) disimpan di deliverables/runtime-regression-2026-11-17 dan dua bukti utama disalin hash-identik ke folder kuliah/bukti-runtime. BACA_DULU.md menjelaskan launcher dan batas verifikasi.

Ada Compatibility Warning pada start: minimum disarankan 16384 MiB, Windows dapat memakai 16107 MiB. Ditutup melalui Return tanpa menyembunyikan warning berikutnya atau mengubah setting. Windows computer-use gagal capture jendela dengan window crop is outside captured monitor. Upaya keyboard posisi tidak menghasilkan capture yang bisa diverifikasi; jangan klaim posisi jendela telah diperbaiki. Pemeriksaan terakhir menggunakan ADB screenshot/UIAutomator (file diagnosis /data/local/tmp/presensiin-window.xml), bukan input koordinat Windows lama. Layar terakhir mahasiswa 2 berada pada Riwayat/filter Alpha. Tidak ada penulisan/koreksi data presensi pada tahap persistensi ini.

Launcher memakai flag proses setiap kali dijalankan dan tidak mempersistenkan GPU/Vulkan ke config.ini. Jalankan emulator melalui launcher untuk mengulang kondisi tersebut, lalu gunakan Run IDE pada perangkat yang sudah aktif. RAM tetap 2 GB; konfigurasi Quick tetap disimpan tetapi launcher mengoverride penggunaan snapshot. Stabilitas jangka panjang dan semua beban kerja belum diuji. Tidak menjalankan ulang tes Flutter karena tahap ini tidak mengubah kode Flutter; baseline terbaru tetap 96 lulus/analyzer bersih. Tidak ada APK release, commit atau push baru.

## Pembaruan 17 November 2026 — posisi emulator diperbaiki

Sumber: screenshot Putra menunjukkan bagian atas emulator keluar layar dan permintaan iya coba benahi deh. File emulator-user.ini awal menunjukkan x100/y100/scale -1. Setelah emulator ditutup normal melalui adb emu kill, file dicadangkan sebelum perubahan. Uji x600/y40/scale0.3 membuat capture Windows berhasil dan seluruh title bar tampak; drag title bar juga berhasil. Pengujian penutupan berikutnya membuktikan emulator mereset x100/y100/scale-1 lagi, sehingga perbaikan satu kali tidak persisten.

Launcher deliverables/emulator/Mulai-Emulator-PresensiIN.cmd dan salinan folder kuliah kini menormalkan hanya window.x=650, window.y=20, window.scale=0.300000 setiap start, setelah guard proses qemu aktif. Ada validasi setiap key tepat satu, backup konfigurasi sekali bila belum ada, dan launcher berhenti jika konfigurasi tidak valid. Versi launcher lama dicadangkan sebelum perubahan. Backup konfigurasi pertama: C:/Users/Rizqullah Saputra/.android/avd/Medium_Phone.avd/emulator-user.ini.backup-position-20261117-085157; backup tambahan sebelum centering serta emulator-user.ini.before-presensiin-window-fix juga dipertahankan.

Uji guard launcher baru pada emulator aktif: PID dan hash konfigurasi tidak berubah. Uji start dari kondisi mati: file yang direset ke -1 dikoreksi otomatis dan proses qemu dibuka dengan flag GPU host/Vulkan off/no-snapshot. Capture Windows berhasil: jendela utama utuh, origin x812/y25, screenshot 326x751, toolbar terlihat. Warning rekomendasi RAM muncul dan ditutup melalui Return tanpa menonaktifkan warning. Tidak mengubah RAM, security, driver, source Flutter, database atau presensi. BACA_DULU.md diselaraskan di source dan folder kuliah. Posisi ini diuji untuk monitor/DPI yang sekarang; belum menguji monitor lain.

## Pembaruan 17 November 2026 — persiapan paket kelompok 1.1.0

Putra secara eksplisit meminta paket ZIP terbaru siap dikirim dan push Git. Versi pubspec ditingkatkan dari 1.0.0+1 menjadi 1.1.0+20261117. Verifikasi akhir baru dijalankan: Flutter 96 lulus, analyzer bersih, Security Rules lokal 59 lulus. APK release baru berhasil dibangun 53.544.674 byte; signature v2 terverifikasi dan masih Android Debug. SHA256 75B096B11DEE0376C2121D6583B1F095C8D746DAA3E0CE97B441D560EAB99A04.

APK release dipasang sebagai update tanpa menghapus data, versi terpasang diperiksa, dan runtime mahasiswa 2/riwayat/filter Alpha berhasil dilihat. Screenshot aktual 06-release-1.1.0-alpha.png. README dan docs/releases/2026-11-17-1.1.0.md memuat status terbaru, batas verifikasi, serta perbedaan kandidat lama. Akun/password uji tidak dimasukkan ke paket. Tahap berikutnya pada saat catatan ini dibuat: commit source terverifikasi, arsipkan source dari commit tersebut, buat paket ZIP berisi APK+source+manifest/panduan, push branch feat/presensiin-portfolio-redesign dan verifikasi hash remote. Jangan menganggap catatan tahap berikut ini sudah bukti push/ZIP selesai; hasil aktual perlu dilihat pada keluaran perintah berikutnya dan manifest paket.
