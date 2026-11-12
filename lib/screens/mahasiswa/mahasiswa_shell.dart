import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/floating_nav_bar.dart';
import 'dashboard_mahasiswa_screen.dart';
import 'riwayat_screen.dart';

/// Shell mahasiswa: Beranda | Kelas | Riwayat.
class MahasiswaShell extends StatefulWidget {
  final UserModel user;
  const MahasiswaShell({super.key, required this.user});

  @override
  State<MahasiswaShell> createState() => _MahasiswaShellState();
}

class _MahasiswaShellState extends State<MahasiswaShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MahasiswaProvider(SessionService(), widget.user),
      child: Builder(
        builder: (context) {
          final screens = [
            DashboardMahasiswaScreen(
              user: widget.user,
              // Pintasan dari beranda ke tab Riwayat — memperjelas akses
              // yang sebelumnya hanya ada pada bilah navigasi bawah.
              onBukaRiwayat: () {
                setState(() => _selectedIndex = 2);
                context.read<MahasiswaProvider>().muatRiwayat();
              },
            ),
            const _PendingClassScreen(
              title: 'Kelas Saya',
              message: 'Daftar kelas sedang disiapkan.',
            ),
            RiwayatScreen(user: widget.user),
          ];

          return Scaffold(
            body: IndexedStack(index: _selectedIndex, children: screens),
            bottomNavigationBar: FloatingNavBar(
              currentIndex: _selectedIndex,
              onChanged: (i) {
                setState(() => _selectedIndex = i);
                if (i == 2) {
                  context.read<MahasiswaProvider>().muatRiwayat();
                }
              },
              destinations: const [
                FloatingNavDestination(
                  icon: Icons.home_outlined,
                  label: 'Beranda',
                ),
                FloatingNavDestination(
                  icon: Icons.layers_outlined,
                  label: 'Kelas',
                ),
                FloatingNavDestination(
                  icon: Icons.history_outlined,
                  label: 'Riwayat',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PendingClassScreen extends StatelessWidget {
  const _PendingClassScreen({required this.title, required this.message});
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          style: const TextStyle(color: AppColors.textMuted),
        ),
      ),
    ),
  );
}
