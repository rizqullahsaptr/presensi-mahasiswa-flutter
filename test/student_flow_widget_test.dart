import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/session_provider.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/dashboard_mahasiswa_screen.dart';
import 'package:presensi_mahasiswa/services/session_service.dart';
import 'package:provider/provider.dart';

const studentFixture = UserModel(
  uid: 'fixture-mhs',
  nama: 'Putra Saputra',
  email: 'fixture@example.test',
  identitas: 'M001',
  role: 'mahasiswa',
);

void main() {
  testWidgets('student home has no large clock or attendance status actions', (
    tester,
  ) async {
    final provider = MahasiswaProvider(FakeDashboardService(), studentFixture);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: DashboardMahasiswaScreen(user: studentFixture),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Hai, Putra'), findsOneWidget);
    expect(find.text('Masukkan kode'), findsOneWidget);
    expect(find.text('Aktivitas terakhir'), findsOneWidget);
    expect(find.textContaining('AM'), findsNothing);
    expect(find.text('Izin'), findsNothing);
    expect(find.text('Alpha'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('code control opens a six-character input sheet', (tester) async {
    final provider = MahasiswaProvider(FakeDashboardService(), studentFixture);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(
          home: DashboardMahasiswaScreen(user: studentFixture),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Masukkan kode'));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan kode sesi'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.maxLength, 6);
    expect(find.text('Lanjutkan'), findsOneWidget);
  });
}

class FakeDashboardService extends SessionService {
  FakeDashboardService() : super.withReaderForTesting((_) async => null);

  @override
  Future<List<Map<String, dynamic>>> getRiwayatMahasiswa(
    String studentId,
  ) async => [];
}
