import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../models/session_model.dart';
import '../../models/attendance_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/session_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_tokens.dart';
import '../../utils/validators.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/attendance_code_control.dart';
import '../../widgets/recent_activity_card.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/soft_icon_badge.dart';
import 'detail_sesi_mahasiswa_screen.dart';

class DashboardMahasiswaScreen extends StatefulWidget {
  final UserModel user;

  /// Pintasan menuju tab Riwayat Kehadiran pada shell mahasiswa.
  /// Dua responden uji kegunaan tidak menemukan menu Riwayat sendiri,
  /// sehingga pintasan ini ditambahkan pada beranda tanpa membuat fitur baru.
  final VoidCallback? onBukaRiwayat;

  const DashboardMahasiswaScreen({
    super.key,
    required this.user,
    this.onBukaRiwayat,
  });

  @override
  State<DashboardMahasiswaScreen> createState() =>
      _DashboardMahasiswaScreenState();
}

class _DashboardMahasiswaScreenState extends State<DashboardMahasiswaScreen> {
  final _kodeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MahasiswaProvider>().muatRiwayat();
    });
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _cariSesi() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<MahasiswaProvider>();
    await provider.cariSesi(_kodeCtrl.text.trim().toUpperCase());

    if (!mounted) return;
    final status = provider.presensiStatus;
    final sesi = provider.sesiDitemukan;

    if (status == PresensiStatus.idle && sesi != null) {
      // Kode valid & sesi aktif — buka detail sesi
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: DetailSesiMahasiswaScreen(
              session: sesi,
              kode: _kodeCtrl.text.trim().toUpperCase(),
            ),
          ),
        ),
      ).then((_) {
        provider.resetPresensiStatus();
        _kodeCtrl.clear();
      });
    } else {
      _showStatusDialog(status, sesi?.judulSesi);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  Future<void> _showCodeSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: SoftIconBadge(icon: Icons.crop_free_rounded, size: 56),
              ),
              const SizedBox(height: 20),
              Text(
                'Masukkan kode sesi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              const Text(
                'Gunakan 6 karakter yang dibagikan dosen.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _kodeCtrl,
                autofocus: true,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Kode presensi',
                  hintText: 'AB3X7K',
                  counterText: '',
                ),
                validator: Validators.kodePresensi,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.pop(sheetContext);
                  _cariSesi();
                },
                child: const Text('Lanjutkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusDialog(PresensiStatus status, String? judulSesi) {
    String title, message;
    IconData icon;
    Color iconColor;

    switch (status) {
      case PresensiStatus.kodeError:
        title = 'Kode Tidak Ditemukan';
        message =
            'Kode yang kamu masukkan tidak valid. Kode presensi terdiri dari '
            '6 karakter huruf atau angka, misalnya AB3X7K. Periksa kembali '
            'kode dari dosen.';
        icon = Icons.error_outline;
        iconColor = Colors.red;
        break;
      case PresensiStatus.sesiTidakAktif:
        title = 'Sesi Sudah Ditutup';
        message = judulSesi != null
            ? 'Sesi "$judulSesi" sudah ditutup oleh dosen, sehingga kodenya '
                  'tidak dapat dipakai lagi. Hubungi dosen bila kamu perlu '
                  'mencatat kehadiran.'
            : 'Sesi sudah ditutup oleh dosen, sehingga kodenya tidak dapat '
                  'dipakai lagi. Hubungi dosen bila kamu perlu mencatat '
                  'kehadiran.';
        icon = Icons.lock_outline;
        iconColor = Colors.orange;
        break;
      case PresensiStatus.koneksiError:
        title = 'Koneksi Gagal';
        message =
            'Tidak dapat terhubung ke server. Periksa koneksi internet kamu, '
            'lalu tekan Coba Lagi.';
        icon = Icons.wifi_off;
        iconColor = Colors.grey;
        break;
      default:
        return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 8),
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          if (status == PresensiStatus.koneksiError)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<MahasiswaProvider>().resetPresensiStatus();
                _cariSesi();
              },
              child: const Text('Coba Lagi'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<MahasiswaProvider>().resetPresensiStatus();
            },
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MahasiswaProvider>();
    final isLoading = provider.presensiStatus == PresensiStatus.loading;
    final recent = provider.riwayat.isEmpty ? null : provider.riwayat.first;
    final recentSession = recent?['session'] as SessionModel?;
    final recentAttendance = recent?['attendance'] as AttendanceModel?;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hai, ${widget.user.nama.split(' ').first}',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Siap untuk kuliah hari ini?',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Profil',
                    onSelected: (value) {
                      if (value == 'logout') _confirmLogout();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'logout', child: Text('Keluar')),
                    ],
                    child: InitialsAvatar(name: widget.user.nama, radius: 23),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SoftCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.powderBlue,
                      child: Icon(
                        Icons.layers_outlined,
                        size: 18,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recentSession?.isAktif == true
                                ? 'Sesi aktif'
                                : 'Pertemuan terakhir',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            recentSession?.judulSesi ?? 'Belum ada sesi aktif',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: AppColors.navy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AttendanceCodeControl(
                        onTap: isLoading ? null : _showCodeSheet,
                      ),
                      if (isLoading)
                        const Positioned(
                          bottom: 18,
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Aktivitas terakhir',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (provider.loadingRiwayat)
                const Center(child: CircularProgressIndicator(strokeWidth: 2))
              else if (provider.riwayatError)
                SoftCard(
                  onTap: provider.muatRiwayat,
                  child: const Text(
                    'Riwayat gagal dimuat. Ketuk untuk mencoba lagi.',
                  ),
                )
              else if (recentSession != null && recentAttendance != null)
                RecentActivityCard(
                  title: recentSession.judulSesi,
                  subtitle: recentSession.nomorPertemuan == null
                      ? 'Sesi lama'
                      : 'Pertemuan ${recentSession.nomorPertemuan}',
                  status: recentAttendance.status,
                  onTap: widget.onBukaRiwayat,
                )
              else
                SoftCard(
                  onTap: widget.onBukaRiwayat,
                  child: const Text('Belum ada aktivitas presensi.'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
