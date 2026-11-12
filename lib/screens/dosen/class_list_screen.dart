import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/class_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/soft_card.dart';
import 'class_detail_screen.dart';
import 'create_class_screen.dart';

class LecturerClassListScreen extends StatelessWidget {
  const LecturerClassListScreen({super.key, this.recapOnly = false});
  final bool recapOnly;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LecturerClassProvider>();
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 24,
        title: Text(recapOnly ? 'Rekap Kelas' : 'Kelas Saya'),
        actions: recapOnly
            ? null
            : [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF0F3FA),
                    shape: const StadiumBorder(),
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
                const SizedBox(width: 8),
              ],
      ),
      body: AsyncStateView(
        loading: provider.streamState == ClassStreamState.loading,
        error: provider.streamState == ClassStreamState.error
            ? provider.errorMessage
            : null,
        empty:
            provider.streamState == ClassStreamState.data &&
            provider.classes.isEmpty,
        emptyMessage: recapOnly
            ? 'Belum ada kelas untuk direkap.'
            : 'Belum ada kelas. Buat kelas pertama untuk memulai.',
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: provider.classes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = provider.classes[index];
            return SoftCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LecturerClassDetailScreen(
                    classModel: item,
                    initialTab: recapOnly ? 2 : 0,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.powderBlue,
                    child: Icon(Icons.layers_outlined, color: AppColors.navy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.namaMataKuliah,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Kelas ${item.labelKelas} • ${item.semester}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (!recapOnly) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Kode ${item.joinCode}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyAccent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_outward,
                    size: 18,
                    color: AppColors.navy,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
