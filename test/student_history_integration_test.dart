import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:presensi_mahasiswa/models/session_model.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/session_provider.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/riwayat_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/dashboard_mahasiswa_screen.dart';
import 'package:presensi_mahasiswa/services/session_service.dart';
import 'package:presensi_mahasiswa/theme/app_theme.dart';
import 'package:presensi_mahasiswa/widgets/recent_activity_card.dart';

const student = UserModel(
  uid: 'm2',
  nama: 'Mahasiswa Demo 2',
  email: 'fixture@example.test',
  identitas: 'M002',
  role: 'mahasiswa',
);

Map<String, Object?> historyFixture() => {
  'users/m2/participantSessionIds': {
    'closed': true,
    'active': true,
    'present': true,
  },
  'users/m2/attendanceSessionIds': {'legacy': true, 'present': true},
  'sessions/closed': {
    'classId': 'c1',
    'nomorPertemuan': 2,
    'judulSesi': 'Uji Alpha',
    'lecturerId': 'd1',
    'kodePresensi': 'ABC123',
    'status': 'ditutup',
    'waktuDibuat': 3000,
    'waktuDitutup': 4000,
  },
  'sessions/active': {
    'classId': 'c1',
    'nomorPertemuan': 3,
    'judulSesi': 'Masih aktif',
    'lecturerId': 'd1',
    'kodePresensi': 'DEF456',
    'status': 'aktif',
    'waktuDibuat': 2000,
    'waktuDibuka': 2500,
  },
  'sessions/present': {
    'classId': 'c1',
    'nomorPertemuan': 1,
    'judulSesi': 'Sudah hadir',
    'lecturerId': 'd1',
    'kodePresensi': 'GHI789',
    'status': 'ditutup',
    'waktuDibuat': 1000,
  },
  'attendance/present/m2': {'status': 'Hadir', 'waktuPresensi': 1100},
  'sessions/legacy': {
    'judulSesi': 'Riwayat lama',
    'lecturerId': 'd1',
    'kodePresensi': 'JKL123',
    'status': 'ditutup',
    'waktuDibuat': 500,
  },
  'attendance/legacy/m2': {'status': 'Izin', 'waktuPresensi': 600},
};

MahasiswaProvider providerFor(Map<String, Object?> stored) => MahasiswaProvider(
  SessionService.withReaderForTesting((path) async => stored[path]),
  student,
);

void main() {
  test('student history includes closed absences and preserves legacy records without duplicates', () async {
    final provider = providerFor(historyFixture());
    addTearDown(provider.dispose);
    await provider.muatRiwayat();
    expect(provider.riwayatError, isFalse);
    expect(
      provider.riwayat.map(
        (item) => (item['session'] as SessionModel).sessionId,
      ),
      ['closed', 'active', 'present', 'legacy'],
    );
    expect(provider.riwayat.map((item) => item['displayStatus']), [
      'Alpha',
      'Belum presensi',
      'Hadir',
      'Izin',
    ]);
    expect(provider.riwayat.first['attendance'], isNull);
  });

  testWidgets(
    'Alpha filter shows closed absence without treating active session as Alpha',
    (tester) async {
      final provider = providerFor(historyFixture());
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.theme,
            home: const RiwayatScreen(user: student),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Uji Alpha'), findsOneWidget);
      expect(find.text('Belum presensi'), findsOneWidget);
      expect(find.textContaining('Sesi ditutup'), findsOneWidget);
      await tester.tap(find.text('Alpha').first);
      await tester.pumpAndSettle();
      expect(find.text('Uji Alpha'), findsOneWidget);
      expect(find.text('Masih aktif'), findsNothing);
      expect(find.text('Riwayat lama'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'latest activity displays derived Alpha without inventing an attendance record',
    (tester) async {
      final provider = providerFor(historyFixture());
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.theme,
            home: const DashboardMahasiswaScreen(user: student),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final activity = tester.widget<RecentActivityCard>(
        find.byType(RecentActivityCard),
      );
      expect(activity.title, 'Uji Alpha');
      expect(activity.status, 'Alpha');
      expect(tester.takeException(), isNull);
    },
  );
}
