import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/class_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/class_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/soft_card.dart';
import 'class_detail_screen.dart';
import 'create_class_screen.dart';
import 'legacy_session_archive_screen.dart';

class LecturerDashboardScreen extends StatelessWidget {
  const LecturerDashboardScreen({super.key, required this.user});

  final UserModel user;

  Future<void> _confirmLogout(BuildContext context) async {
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
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LecturerClassProvider>();
    final classes = provider.classes.take(3).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('PresensiIN'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Profil',
            onSelected: (value) {
              if (value == 'logout') _confirmLogout(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Keluar')),
            ],
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: InitialsAvatar(name: user.nama, radius: 18),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Hai, ${_firstName(user.nama)}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola kelas dan kehadiran dari satu tempat.',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          SoftCard(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.powderBlue,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: const Icon(
                    Icons.layers_outlined,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${provider.classes.length} kelas',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${provider.classes.where((item) => item.isActive).length} kelas aktif',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: provider,
                        child: const CreateClassScreen(),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Buat'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Kelas terbaru',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (provider.streamState == ClassStreamState.loading)
            const Padding(
              padding: EdgeInsets.all(36),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.streamState == ClassStreamState.error)
            const _MessageCard(message: 'Kelas gagal dimuat. Coba lagi nanti.')
          else if (classes.isEmpty)
            const _MessageCard(
              message: 'Belum ada kelas. Buat kelas pertama untuk memulai.',
            )
          else
            ...classes.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ClassCard(classModel: item),
              ),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LegacySessionArchiveScreen(),
              ),
            ),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Lihat Sesi Lama'),
          ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.classModel});

  final ClassModel classModel;

  @override
  Widget build(BuildContext context) => SoftCard(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LecturerClassDetailScreen(classModel: classModel),
      ),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: AppColors.powderBlue,
          child: Icon(Icons.school_outlined, color: AppColors.navy),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                classModel.namaMataKuliah,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                'Kelas ${classModel.labelKelas} • ${classModel.semester}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_outward, size: 18, color: AppColors.navy),
      ],
    ),
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => SoftCard(
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textMuted),
    ),
  );
}

String _firstName(String value) {
  final parts = value.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? 'Dosen' : parts.first;
}
