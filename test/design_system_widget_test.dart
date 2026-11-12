import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/theme/app_tokens.dart';
import 'package:presensi_mahasiswa/widgets/attendance_code_control.dart';
import 'package:presensi_mahasiswa/widgets/initials_avatar.dart';
import 'package:presensi_mahasiswa/widgets/soft_card.dart';

void main() {
  test('approved navy tokens remain exact', () {
    expect(AppColors.navy, const Color(0xFF18334F));
    expect(AppColors.navyAccent, const Color(0xFF244E73));
    expect(AppColors.mediumBlue, const Color(0xFF5E8FB5));
    expect(AppColors.powderBlue, const Color(0xFFE8EFF6));
    expect(AppColors.background, const Color(0xFFF7F8FA));
  });

  testWidgets(
    'shared cards, initials, and six-slot code control render compactly',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SoftCard(child: Text('Kelas Saya')),
                  InitialsAvatar(name: 'Muhammad Rizqullah Saputra'),
                  AttendanceCodeControl(code: 'AB12CD'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('MR'), findsOneWidget);
      for (final character in 'AB12CD'.split('')) {
        expect(find.text(character), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
