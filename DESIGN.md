# PresensiIN — Design Specification

Tanggal penyusunan: 13 November 2026 (WIB). Acuan implementasi diperiksa sampai commit `37bfa48`.

Revisi visual 15 November 2026, arahan langsung Putra dari screenshot kelas: tingkatkan pemisahan kartu dan latar; sudut menu status dan efek tekan tiga tab harus mengikuti bentuk membulat. Revisi ini memperbarui token permukaan di bawah, dengan palet navy tetap.

Dokumen ini menjadi acuan UI/UX proyek, bukan laporan akademik. Disusun dari prototype yang dipilih Putra dan revisi percakapan 12–13 November 2026. Penyusunan dokumen ini tidak berarti seluruh target di bawah sudah diterapkan atau diuji pada perangkat.

## 1. Sumber keputusan dan prioritas

1. Revisi terbaru pengguna menjadi prioritas.
2. Dokumen ini menjelaskan aturan visual dan interaksi yang harus diikuti.
3. [Prototype approved](docs/assets/presensiin-ui-approved-2026-11-12.png) menjadi acuan komposisi, proporsi, bentuk, dan nuansa.
4. [PRD/desain produk awal](docs/superpowers/specs/2026-11-12-presensiin-portfolio-redesign-design.md) menjelaskan tujuan, role, serta aturan bisnis.
5. Source menunjukkan implementasi aktual, bukan otomatis bukti kesesuaian desain.

Jika source dan prototype berbeda, catat perbedaannya dan perbaiki source. Jangan menganggap screenshot hasil implementasi sebagai pengganti persetujuan prototype. Ketentuan laporan/paket pengumpulan historis tidak menjadi scope pekerjaan UI saat ini; pengguna sudah menyatakan tidak memakai laporan lagi.

## 2. Identitas dan prinsip

**Arah visual:** soft navy, tenang, ringkas, dengan permukaan off-white dan efek timbul lembut. Terinspirasi referensi attendance yang diberikan pengguna, disesuaikan untuk presensi perkuliahan.

- Konten dan aksi utama terbaca sebelum dekorasi.
- Bentuk kartu dan bayangan harus konsisten antarlayar.
- Gunakan ruang kosong secukupnya; ukuran elemen tidak dibesarkan hanya untuk mengisi layar.
- Navy/biru menjadi aksen aktif dan sukses. Hindari aksen hijau pada design system utama.
- Bayangan membantu menunjukkan lapisan, tetapi label, border, dan kontras tetap harus cukup tanpa bayangan.
- Tidak ada jam/tanggal besar di dashboard. Status bar Android sudah menyediakan waktu.
- Tidak ada tombol Hadir/Izin/Alpha ambigu di dashboard. Aktivitas terakhir menjadi penggantinya.
- Pemicu menu akun memakai ikon orang + label `Profil` + chevron putih pada tombol navy, agar fungsi akun/keluar jelas. Foto pada prototype adalah placeholder, bukan aset profil aplikasi.
- Semua angka, nama kelas, dan pertemuan runtime berasal dari data yang tersedia. Angka prototype bukan data aplikasi.

## 3. Design tokens

Sumber utama token: [app_tokens.dart](lib/theme/app_tokens.dart). Tema global: [app_theme.dart](lib/theme/app_theme.dart).

### Warna

| Peran | Nilai | Penggunaan |
|---|---|---|
| Navy | `#18334F` | Aksi utama, ikon, identitas |
| Navy accent | `#244E73` | Bagian terang tombol/indikator aktif |
| Medium blue | `#5E8FB5` | Aksen status Hadir |
| Powder blue | `#E8EFF6` | Badge dan track progress |
| Background | `#E9EEF5` | Latar halaman biru abu, lebih tegas terhadap kartu |
| Surface | `#FFFFFF` | Permukaan netral |
| Surface soft | `#F7F9FD` | Ujung gradasi kartu |
| Text | `#17212B` | Judul dan teks utama |
| Muted | `#687582` | Keterangan sekunder |
| Border | `#DCE4EC` | Pembatas ringan |
| Danger | `#B64B55` | Error dan Alpha |
| Warning | `#C07A2B` | Sakit/peringatan yang relevan |

Warna permukaan tambahan yang saat ini masih berada di komponen:

- Kartu: diagonal `#FFFFFF → #F7F9FD` (token bersama), border `#DCE4EC`.
- Input: putih `#FFFFFF`; border `#8296AB` setebal 1,2 dp, label navy accent; focus ring tetap navy.
- Dialog/bottom sheet: `#F5F7FC`.
- Floating navigation: `#FFFFFF`, border `#DCE4EC`.
- Lingkaran presensi: `#F0F3FA`.

**Progress wajib:** horizontal matte `#18334F → #3F6F96 → #6EA5D0`. Panjang fill berdasarkan data, dibatasi 0–100%; track tetap terlihat. Loading/error tidak boleh ditampilkan sebagai nilai nol yang seolah sudah terverifikasi.

### Tipografi

Gunakan Roboto/system sans-serif yang konsisten; jangan menambah font dekoratif.

| Peran | Ukuran target | Bobot |
|---|---:|---:|
| Sapaan/judul halaman utama | 22–24 sp | 700–800 |
| Judul detail/app bar | 18 sp | 700 |
| Judul kartu/section | 16–18 sp | 700–800 |
| Isi utama | 14 sp | 400–500 |
| Subtitle kelas/topik | 12–13 sp | 400–500 |
| Badge/keterangan ringkas | 11–12 sp | 500–700 |
| Kode input di form | 22 sp, letter spacing 6 | 700 |

Batasi ellipsis pada konten ringkas seperti kartu. Judul panjang di detail harus tetap dapat dibaca. Jangan mengecilkan semua teks untuk memaksa layout muat.

### Spacing, bentuk, dan bayangan

- Skala spacing: `4, 8, 12, 16, 24, 32 dp`.
- Margin horizontal halaman: 20–24 dp; dashboard/daftar kelas utama 24 dp.
- Padding kartu: 16 dp untuk ringkasan, 22 dp untuk kartu kelas/pertemuan.
- Jarak antarkartu: 12–20 dp sesuai kepadatan informasi.
- Radius: kecil 12 dp, kartu/input 18 dp, panel besar 26–28 dp, pill 999 dp.
- Bayangan kartu: putih kiri atas (offset −4/−4, blur 12), navy transparan kanan bawah (offset 4/7, blur 16).
- Border kartu biru abu tipis; hindari border gelap tebal dan bayangan hitam keras.
- Efek tekan kartu dan navigasi di-clip mengikuti radius permukaannya. Splash ketiga tab mengikuti radius 18 dp, termasuk tab yang belum terpilih.
- Menu status kehadiran: panel putih radius 18 dp, pilihan kotak membulat radius 12 dp/tinggi minimal 48 dp; pilihan aktif memakai powder blue dan centang. Tombol pemicu membulat, dengan label status dan chevron.
- Revisi lanjutan 15 November (screenshot runtime Putra): popup status dipadatkan menjadi lebar 128 dp, membuka 4 dp di bawah tombol dengan sisi kanan sejajar tombol, bukan menempel tepi layar. Tinggi sentuh pilihan tetap 48 dp.

## 4. Komponen bersama

| Komponen | Kontrak tampilan/interaksi | Source |
|---|---|---|
| SoftCard | Permukaan gradient lembut, radius 18; ink response jika dapat diketuk | `lib/widgets/soft_card.dart` |
| SoftIconBadge | Lingkaran gradasi navy accent ke navy, ikon putih; ukuran normal 56–80 dp | `lib/widgets/soft_icon_badge.dart` |
| AttendanceCodeControl | Lingkaran berlapis, kode pill enam slot, tombol Presensi | `lib/widgets/attendance_code_control.dart` |
| FloatingNavBar | Pill bawah, tiga tujuan, lingkaran navy pada item terpilih | `lib/widgets/floating_nav_bar.dart` |
| RecentActivityCard | Judul, pertemuan, badge status dan chevron; menuju riwayat | `lib/widgets/recent_activity_card.dart` |
| AccountMenuButton | Tombol navy, ikon profil putih + label + chevron, tinggi sentuh 48 dp; menu menampilkan nama akun dan Keluar dengan ikon logout | `lib/widgets/account_menu_button.dart` |
| SessionWeekPicker | Strip tujuh hari, navigasi minggu, pemilih tanggal, hapus filter | `lib/widgets/session_week_picker.dart` |

Detail geometri kontrol presensi saat ini: area 320×320 dp; lingkaran 312/274/236 dp; area isi 202 dp; tombol 134×44 dp. Geometri boleh menyusut proporsional di layar sempit. Target area sentuh tetap minimal 48×48 dp; tombol 44 dp saat ini perlu ruang sentuh tambahan, bukan alasan mengecilkan target aksesibilitas.

Floating navigation: tinggi 66 dp, margin horizontal 32 dp, jarak bawah 18 dp di luar inset; indikator terpilih 46×46 dp. Ikon 23 dp. Label tidak ditulis di visual agar sesuai prototype, tetapi tetap tersedia lewat semantics dan tooltip. Tujuan ketiga mengikuti role; tidak mengganti ikon ke Profil hanya demi menyalin gambar.

Tombol utama: navy, teks putih, pill, tinggi minimal 48 dp. Tombol sekunder: permukaan lembut atau outline ringan. Hindari dua tombol besar yang bersaing pada satu kartu.

Input: radius 18, padding 16/14 dp; focus ring navy 1,4 dp; error inline tetap jelas. Tombol loading dinonaktifkan agar operasi tidak terkirim berulang.

## 5. Navigasi dan layout per layar

### Mahasiswa — Beranda

Urutan: sapaan + avatar → kartu konteks kelas/pertemuan → kontrol presensi konsentris → Aktivitas terakhir → floating navigation.

- Sapaan dan avatar menjadi header utama; tidak perlu app bar kedua bertuliskan PresensiIN.
- Kartu konteks harus menyebut apakah data itu sesi aktif atau pertemuan terakhir. Riwayat lama tidak boleh dilabeli kelas aktif.
- Ketuk input/presensi membuka bottom sheet kode; enam slot bukan pemindai QR sungguhan.
- Aktivitas terakhir membuka Riwayat; tidak mengirim presensi.
- Beranda/Kelas/Riwayat menjadi tiga tujuan navigasi mahasiswa; logout ada pada menu Profil dengan konfirmasi.

### Mahasiswa — Kelas Saya

Header kiri `Kelas Saya`, aksi pill `+ Gabung` di kanan. Kartu berisi nama mata kuliah, kelas/semester, panah membulat, `x dari y hadir`, lalu bar gradasi. Tidak menambah ikon/statistik dekoratif yang tidak ada manfaatnya.

Kode kelas dan kode sesi adalah dua hal berbeda. Form Gabung wajib menyebut `Kode kelas`, bukan `Kode presensi`.

### Detail kelas/pertemuan dosen

Header nama mata kuliah dan kelas/semester; back control; tab pill `Peserta / Pertemuan / Rekap`. Selected tab navy dengan ikon dan teks putih.

Tab Pertemuan: strip kalender mingguan → judul section dan aksi kecil Buat Pertemuan → kartu pertemuan. Kartu: judul Pertemuan N, topik, informasi tambahan jika ada, panah kelola kehadiran, kode jika sesi aktif, badge status + rasio hadir, progress, tombol Buka/Tutup Sesi kecil di kanan bawah.

**Semantik kalender aktual:** memfilter `waktuDibuat`, diberi label `Tanggal pertemuan dibuat`. Ini belum merupakan jadwal kuliah. Tidak boleh menampilkan kalender seolah jadwal resmi. Ketuk hari memfilter; ketuk hari yang sama atau Semua tanggal menghapus filter. Panah memindahkan minggu; judul membuka date picker.

Tab Peserta: kode gabung, jumlah aktif, pencarian nama/NIM, dan daftar anggota dengan status aktif. Tab Rekap: ringkasan kehadiran nyata dan empat status. Akses tetap sesuai role.

### Detail kelas mahasiswa

Header ringkas, badge ikon kelas, kartu identitas kelas/status, dan kartu deskripsi. Saat ini belum setara dengan detail dosen yang memiliki Peserta/Pertemuan/Rekap. Jangan menampilkan kontrol dosen atau data peserta lain untuk mengejar kemiripan visual.

### Riwayat

Header kiri dengan refresh kanan; filter status pill horizontal; kartu lembut berisi judul, informasi pertemuan, waktu catatan, dan badge status. Selected filter navy/putih; unselected navy di atas permukaan terang. Tarik untuk refresh tetap tersedia.

### Login dan form

- Login: ikon lembut, identitas PresensiIN, panel Selamat datang, email/password, tombol Masuk. Tidak menambahkan registrasi/lupa password sebelum fiturnya tersedia.
- Buat Kelas: ikon + pengantar ringkas di atas satu panel form, tombol utama di dalam panel. Semua isi dapat discroll.
- Gabung/Input sesi: bottom sheet membulat, ikon kecil, judul, petunjuk, input kode terpusat, satu tombol utama; padding mengikuti keyboard dan safe area.
- Detail sesi mahasiswa: kartu informasi, status, kode, dan tombol konfirmasi; sukses memakai ikon check navy dan satu tombol kembali.
- Dialog: radius 26, permukaan terang, judul 20 sp; error boleh memakai ikon semantik merah. Jangan mengubah semua error menjadi biru sehingga maknanya hilang.

## 6. State dan isi

Setiap layar data harus membedakan loading, empty, error, dan data tersedia. Data lama saat refresh gagal harus diberi penanda. Pesan kesalahan menyebut tindakan berikutnya; jangan menampilkan stack trace atau detail rules kepada pengguna.

- `Belum presensi`: belum ada catatan saat sesi aktif.
- `Alpha`: peserta snapshot tanpa catatan setelah sesi ditutup.
- `Hadir/Izin/Sakit/Alpha`: status eksplisit sesuai data.
- Presensi ganda: jelaskan sudah tercatat; jangan tampilkan sukses seolah record baru dibuat.
- Sesi lama: mode baca saja dengan label yang jelas.

Tidak menyertakan password, token, akun pribadi, atau data orang lain sebagai isi desain/demo. Fixture screenshot harus diberi label sintetis di konteks pengujiannya.

## 7. Responsivitas dan aksesibilitas

- Semua ukuran Flutter memakai dp/sp, bukan piksel fisik screenshot.
- Basis pemeriksaan visual saat ini 390×844 logical pixels; ini ukuran capture, bukan bukti semua perangkat sudah diuji.
- Target review: lebar 320–430 dp, font sistem diperbesar, keyboard terbuka, judul panjang, dan daftar panjang.
- Safe area sistem dan navigasi Android tidak boleh tertutup.
- Form/daftar scroll ketika ruang habis; hindari fixed height yang memotong pesan error.
- Target kontras: WCAG AA 4,5:1 untuk teks normal, 3:1 untuk teks besar/indikator penting. Ini target, belum klaim audit kontras selesai.
- Kontrol ikon memerlukan semantics/tooltip, indikator terpilih, dan target sentuh yang memadai.
- Status tidak dibedakan hanya dengan warna; tampilkan label/ikon.
- Animasi perpindahan indikator sekitar 180 ms; jangan menambah animasi dekoratif yang menghambat presensi.

## 8. Selisih yang harus tetap terlihat

| Area | Kondisi saat dokumen disusun | Target/tindak lanjut |
|---|---|---|
| Fidelity prototype | Komposisi utama sudah didekatkan; belum diverifikasi identik piksel | Bandingkan screenshot nyata dengan prototype pada ukuran logical yang sama |
| Kalender | Tanggal pembuatan sesi, bukan jadwal terpisah | Penjadwalan perlu keputusan kebutuhan dan model data baru |
| Header dashboard | Kartu konteks masih berasal dari riwayat/pertemuan terakhir | Kartu sesi aktif personal perlu sambungan data yang sesuai hak peserta |
| Detail mahasiswa | Identitas/deskripsi kelas; belum daftar pertemuan penuh | Tinjau terhadap PRD tanpa membuka data dosen |
| Filter riwayat | Filter status tersedia | Filter kelas/ringkasan lanjutan pada PRD belum otomatis dianggap selesai |
| Token permukaan | Sejumlah hex/radius/shadow masih inline | Jika diubah lagi, satukan token yang dipakai berulang |
| Aksesibilitas | Semantics/tooltip sebagian tersedia | Audit kontras, text scaling, dan target sentuh belum lengkap |
| APK | Kandidat terdahulu dibangun sebelum revisi UI terakhir | Build baru diperlukan jika pengujian memakai APK, bukan flutter run |

## 9. Workflow perubahan UI

1. Tentukan layar, role, dan masalah yang hendak diperbaiki.
2. Rujuk bagian prototype serta aturan dokumen ini yang relevan.
3. Selesaikan keputusan struktur/alur terlebih dahulu; jangan langsung mengganti warna.
4. Gunakan komponen/token bersama; hindari patch gaya berbeda per layar.
5. Cek state normal, kosong, loading, error, judul panjang, dan keyboard.
6. Render dan bandingkan berdampingan dengan prototype; koreksi proporsi sebelum mengklaim selesai.
7. Jalankan tes yang relevan dan analyzer; uji runtime Android untuk perubahan yang memengaruhi interaksi.
8. Jika desain berubah atas arahan pengguna, perbarui dokumen serta reference yang terpengaruh.

Checklist visual sebelum handoff:

- [ ] Header, radius, spacing, bayangan, dan hierarki sesuai acuan.
- [ ] Semua kontrol terlihat dapat ditekan dan tindakannya sesuai label.
- [ ] Progress memakai data sah dan gradasi yang disetujui.
- [ ] Selected/unselected state terbaca.
- [ ] Tidak ada overflow/teks terpotong pada target layar dan text scaling.
- [ ] Screenshot fixture dibedakan dari runtime nyata.
- [ ] Perbedaan dari prototype dijelaskan, tidak ditutupi oleh klaim “sama persis”.

Checklist ini adalah kriteria review, bukan daftar pengujian yang diklaim sudah lulus.

Revisi lanjutan 15 November 2026, sumber dua screenshot Putra: tombol + Buat pada daftar kelas memakai navy/putih seperti aksi Buat di beranda; SoftIconBadge memakai gradasi navy dan ikon putih; input bersama memakai putih dengan border biru abu lebih tegas serta label navy. Struktur form dan alur aplikasi tetap. Perubahan komponen bersama juga menjangkau login, gabung kelas, pencarian, dan ikon mahasiswa. Bukti runtime Android revisi ini masih perlu diperiksa setelah Hot Restart. Tes koreksi dijeda: screenshot pengguna membuktikan Izin dan rekap 0% (Hadir 0/Izin 1), serta roster kembali Hadir; riwayat mahasiswa saat Izin dan rekap setelah pemulihan belum terbukti.
