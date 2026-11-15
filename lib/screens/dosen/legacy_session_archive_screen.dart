import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/session_model.dart';
import '../../providers/session_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/soft_card.dart';

class LegacySessionArchiveScreen extends StatelessWidget {
  const LegacySessionArchiveScreen({super.key});

  static Route<void> route(BuildContext context) {
    final sessions = context.read<LecturerSessionProvider>();
    return MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider.value(
        value: sessions,
        child: const LegacySessionArchiveScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<LecturerSessionProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sesi Lama')),
      body: StreamBuilder<List<SessionModel>>(
        stream: provider.watchLegacySessions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Arsip sesi gagal dimuat.'));
          }
          final sessions = snapshot.data ?? const <SessionModel>[];
          if (sessions.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada sesi lama.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final session = sessions[index];
              return SoftCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.powderBlue,
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.judulSesi,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            session.informasiPertemuan,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      'Baca saja',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
