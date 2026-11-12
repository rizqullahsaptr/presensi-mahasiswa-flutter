import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/class_service.dart';
import '../../services/session_service.dart';
import '../../widgets/floating_nav_bar.dart';
import 'class_list_screen.dart';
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MahasiswaProvider(SessionService(), widget.user),
        ),
        ChangeNotifierProvider(
          create: (_) => StudentClassProvider(ClassService(), widget.user),
        ),
        ChangeNotifierProvider(
          create: (_) => StudentSessionProvider(SessionService(), widget.user),
        ),
      ],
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
            const StudentClassListScreen(),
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
