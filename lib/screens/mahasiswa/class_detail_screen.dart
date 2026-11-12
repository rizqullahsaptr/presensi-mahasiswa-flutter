import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/soft_icon_badge.dart';

class StudentClassDetailScreen extends StatelessWidget {
  const StudentClassDetailScreen({super.key, required this.classModel});
  final ClassModel classModel;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Kelas')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: SoftIconBadge(icon: Icons.school_outlined, size: 76),
        ),
        const SizedBox(height: 24),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.powderBlue,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  classModel.isActive ? 'Kelas aktif' : 'Diarsipkan',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                classModel.namaMataKuliah,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Kelas ${classModel.labelKelas} • ${classModel.semester}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tentang kelas',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                classModel.deskripsi.isEmpty
                    ? 'Belum ada deskripsi kelas.'
                    : classModel.deskripsi,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
