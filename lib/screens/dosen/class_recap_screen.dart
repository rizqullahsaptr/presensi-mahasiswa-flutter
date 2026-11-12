import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/attendance_summary.dart';
import '../../models/class_model.dart';
import '../../providers/session_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/soft_card.dart';

class ClassRecapScreen extends StatelessWidget {
  const ClassRecapScreen({
    super.key,
    required this.classModel,
    this.embedded = false,
  });
  final ClassModel classModel;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<AttendanceSummary>(
      future: context.read<LecturerSessionProvider>().getClassSummary(
        classModel.classId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Rekap gagal dimuat.'));
        }
        final summary =
            snapshot.data ??
            const AttendanceSummary(hadir: 0, izin: 0, sakit: 0, alpha: 0);
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${summary.attendanceRate.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const Text(
                    'Tingkat kehadiran',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          const ColoredBox(
                            color: AppColors.powderBlue,
                            child: SizedBox.expand(),
                          ),
                          FractionallySizedBox(
                            heightFactor: 1,
                            widthFactor: (summary.attendanceRate / 100).clamp(
                              0,
                              1,
                            ),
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
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Metric(label: 'Hadir', value: summary.hadir),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Metric(label: 'Izin', value: summary.izin),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Metric(label: 'Sakit', value: summary.sakit),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Metric(label: 'Alpha', value: summary.alpha),
                ),
              ],
            ),
          ],
        );
      },
    );
    return embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text('Rekap ${classModel.namaMataKuliah}')),
            body: body,
          );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
    child: Column(
      children: [
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    ),
  );
}
