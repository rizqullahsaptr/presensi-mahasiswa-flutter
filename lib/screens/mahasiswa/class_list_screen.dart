import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/attendance_summary.dart';
import '../../models/session_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/session_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/soft_card.dart';
import 'class_detail_screen.dart';
import 'join_class_sheet.dart';

class StudentClassListScreen extends StatefulWidget {
  const StudentClassListScreen({super.key});

  @override
  State<StudentClassListScreen> createState() => _StudentClassListScreenState();
}

class _StudentClassListScreenState extends State<StudentClassListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<StudentSessionProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final classes = context.watch<StudentClassProvider>();
    final sessions = context.watch<StudentSessionProvider>();
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 24,
        title: const Text(
          'Kelas Saya',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFF0F3FA),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: const StadiumBorder(),
            ),
            onPressed: () => JoinClassSheet.show(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Gabung'),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: AsyncStateView(
        loading: classes.streamState == ClassStreamState.loading,
        error: classes.streamState == ClassStreamState.error
            ? classes.errorMessage
            : null,
        empty:
            classes.streamState == ClassStreamState.data &&
            classes.classes.isEmpty,
        emptyMessage:
            'Belum ada kelas. Gunakan kode dari dosen untuk bergabung.',
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          itemCount: classes.classes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final item = classes.classes[index];
            final summary = _summary(item.classId, sessions.history);
            final progress = summary.total == 0
                ? 0.0
                : summary.attendanceRate / 100;
            return SoftCard(
              padding: const EdgeInsets.all(22),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentClassDetailScreen(classModel: item),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.namaMataKuliah,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SoftCard(
                        padding: EdgeInsets.all(9),
                        child: Icon(
                          Icons.arrow_outward,
                          size: 17,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Kelas ${item.labelKelas} • ${item.semester}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    summary.total == 0
                        ? 'Belum ada riwayat pertemuan'
                        : '${summary.hadir} dari ${summary.total} hadir',
                    style: const TextStyle(fontSize: 13, color: AppColors.navy),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: SizedBox(
                      height: 12,
                      child: Stack(
                        children: [
                          const ColoredBox(
                            color: AppColors.powderBlue,
                            child: SizedBox.expand(),
                          ),
                          FractionallySizedBox(
                            heightFactor: 1,
                            widthFactor: progress.clamp(0, 1),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.progressStart,
                                    AppColors.progressMiddle,
                                    AppColors.progressEnd,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  AttendanceSummary _summary(
    String classId,
    List<Map<String, dynamic>> history,
  ) {
    final statuses = history
        .where(
          (entry) => (entry['session'] as SessionModel?)?.classId == classId,
        )
        .map((entry) => entry['displayStatus'] as String? ?? '')
        .where((status) => status != 'Belum presensi');
    return AttendanceSummary.fromStatuses(statuses);
  }
}
