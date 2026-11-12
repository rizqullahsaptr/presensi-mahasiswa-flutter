import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/class_service.dart';
import '../../services/session_service.dart';
import '../../widgets/floating_nav_bar.dart';
import 'class_list_screen.dart';
import 'lecturer_dashboard_screen.dart';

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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LecturerClassProvider(ClassService(), widget.user),
        ),
        ChangeNotifierProvider(
          create: (_) => LecturerSessionProvider(SessionService(), widget.user),
        ),
      ],
      child: Builder(
        builder: (context) {
          final screens = [
            LecturerDashboardScreen(user: widget.user),
            const LecturerClassListScreen(),
            const LecturerClassListScreen(recapOnly: true),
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
