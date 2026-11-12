import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/widgets/floating_nav_bar.dart';

void main() {
  testWidgets('student navigation is Beranda Kelas Riwayat without Keluar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            currentIndex: 0,
            onChanged: (_) {},
            destinations: const [
              FloatingNavDestination(
                icon: Icons.home_outlined,
                label: 'Beranda',
              ),
              FloatingNavDestination(
                icon: Icons.layers_outlined,
                label: 'Kelas',
              ),
              FloatingNavDestination(icon: Icons.history, label: 'Riwayat'),
            ],
          ),
        ),
      ),
    );

    expect(find.byTooltip('Beranda'), findsOneWidget);
    expect(find.byTooltip('Kelas'), findsOneWidget);
    expect(find.byTooltip('Riwayat'), findsOneWidget);
    expect(find.text('Keluar'), findsNothing);
  });

  testWidgets('lecturer navigation is Beranda Kelas Rekap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            currentIndex: 1,
            onChanged: (_) {},
            destinations: const [
              FloatingNavDestination(
                icon: Icons.home_outlined,
                label: 'Beranda',
              ),
              FloatingNavDestination(
                icon: Icons.layers_outlined,
                label: 'Kelas',
              ),
              FloatingNavDestination(
                icon: Icons.analytics_outlined,
                label: 'Rekap',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byTooltip('Beranda'), findsOneWidget);
    expect(find.byTooltip('Kelas'), findsOneWidget);
    expect(find.byTooltip('Rekap'), findsOneWidget);
  });

  test('test fixture contains no credential', () {
    const user = UserModel(
      uid: 'fixture',
      nama: 'Putra',
      email: 'fixture@example.test',
      identitas: 'M001',
      role: 'mahasiswa',
    );
    expect(user.toMap().containsKey('password'), isFalse);
  });
}
