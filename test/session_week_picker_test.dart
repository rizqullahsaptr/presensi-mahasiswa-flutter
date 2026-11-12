import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/widgets/session_week_picker.dart';

void main() {
  testWidgets(
    'week navigation crosses month and selection toggles date filter',
    (tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SessionWeekPicker(
                anchor: DateTime(2026, 11, 2),
                selected: selected,
                onChanged: (date) => setState(() => selected = date),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      expect(selected, DateTime(2026, 11, 4));
      expect(find.text('Semua tanggal'), findsOneWidget);
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();
      expect(selected, isNull);
      await tester.tap(find.byTooltip('Minggu sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('Oktober 2026'), findsOneWidget);
      await tester.tap(find.byTooltip('Minggu berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
