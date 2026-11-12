import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/floating_nav_bar.dart';
import 'dashboard_dosen_screen.dart';
import 'daftar_sesi_screen.dart';

/// Shell dosen: Beranda | Kelas | Rekap.
class DosenShell extends StatefulWidget {
  final UserModel user;
  const DosenShell({super.key, required this.user});

  @override
  State<DosenShell> createState() => _DosenShellState();
}

class _DosenShellState extends State<DosenShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DosenProvider(SessionService(), widget.user),
      child: Builder(
        builder: (context) {
          final screens = [
            DashboardDosenScreen(user: widget.user),
            DafSesiScreen(user: widget.user),
            const _PendingRecapScreen(),
          ];

          return Scaffold(
            body: IndexedStack(index: _selectedIndex, children: screens),
            bottomNavigationBar: FloatingNavBar(
              currentIndex: _selectedIndex,
              onChanged: (i) => setState(() => _selectedIndex = i),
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
                  icon: Icons.analytics_outlined,
                  label: 'Rekap',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PendingRecapScreen extends StatelessWidget {
  const _PendingRecapScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rekap')),
    body: const Center(
      child: Text(
        'Rekap kelas sedang disiapkan.',
        style: TextStyle(color: AppColors.textMuted),
      ),
    ),
  );
}
