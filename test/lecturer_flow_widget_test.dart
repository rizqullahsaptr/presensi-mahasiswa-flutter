import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/attendance_model.dart';
import 'package:presensi_mahasiswa/models/attendance_summary.dart';
import 'package:presensi_mahasiswa/models/class_member_model.dart';
import 'package:presensi_mahasiswa/models/class_model.dart';
import 'package:presensi_mahasiswa/models/session_model.dart';
import 'package:presensi_mahasiswa/models/session_participant_model.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/class_provider.dart';
import 'package:presensi_mahasiswa/providers/session_provider.dart';
import 'package:presensi_mahasiswa/screens/dosen/class_detail_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/class_list_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/lecturer_dashboard_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/create_class_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/legacy_session_archive_screen.dart';
import 'package:presensi_mahasiswa/services/class_repository.dart';
import 'package:presensi_mahasiswa/services/session_repository.dart';
import 'package:provider/provider.dart';

const lecturerUser = UserModel(
  uid: 'dosen1',
  nama: 'Dosen Demo',
  email: 'dosen@example.com',
  identitas: 'D001',
  role: 'dosen',
);

const classModel = ClassModel(
  classId: 'kelas1',
  lecturerId: 'dosen1',
  namaMataKuliah: 'Mobile Programming',
  labelKelas: 'H',
  semester: 'Ganjil 2026/2027',
  deskripsi: '',
  joinCode: 'ABC123',
  status: 'aktif',
  createdAt: 1,
  updatedAt: 1,
);

void main() {
  for (final recapOnly in [false, true]) {
    testWidgets('class list navigation retains providers (recap=$recapOnly)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _roleRoute(LecturerClassListScreen(recapOnly: recapOnly)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mobile Programming'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (recapOnly) {
        expect(find.text('Tingkat kehadiran'), findsOneWidget);
      } else {
        expect(find.text('Kode gabung kelas'), findsOneWidget);
      }
      await tester.tap(find.text('Pertemuan'));
      await tester.pumpAndSettle();
      expect(find.text('Buat Pertemuan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mobile Programming'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dashboard class navigation retains providers', (tester) async {
    await tester.pumpWidget(
      _roleRoute(const LecturerDashboardScreen(user: lecturerUser)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobile Programming'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Kode gabung kelas'), findsOneWidget);
  });

  testWidgets('dashboard archive navigation retains session provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      _roleRoute(const LecturerDashboardScreen(user: lecturerUser)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat Sesi Lama'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sesi sebelum kelas'), findsOneWidget);
    expect(find.text('Baca saja'), findsOneWidget);
  });

  testWidgets('form buat kelas menolak kolom wajib yang kosong', (
    tester,
  ) async {
    final classProvider = LecturerClassProvider(
      _FakeClassRepository(),
      lecturerUser,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: classProvider,
        child: const MaterialApp(home: CreateClassScreen()),
      ),
    );

    final submit = find.widgetWithText(ElevatedButton, 'Buat Kelas');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();

    expect(find.text('Kolom ini wajib diisi.'), findsNWidgets(2));
    classProvider.dispose();
  });

  testWidgets('detail kelas menyediakan peserta pertemuan dan rekap', (
    tester,
  ) async {
    final classProvider = LecturerClassProvider(
      _FakeClassRepository(),
      lecturerUser,
    );
    final sessionProvider = LecturerSessionProvider(
      _FakeSessionRepository(),
      lecturerUser,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: classProvider),
          ChangeNotifierProvider.value(value: sessionProvider),
        ],
        child: const MaterialApp(
          home: LecturerClassDetailScreen(classModel: classModel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Peserta'), findsOneWidget);
    expect(find.text('Pertemuan'), findsOneWidget);
    expect(find.text('Rekap'), findsOneWidget);
    expect(find.text('Kode gabung kelas'), findsOneWidget);

    classProvider.dispose();
  });

  testWidgets('arsip sesi lama hanya dapat dibaca', (tester) async {
    final sessionProvider = LecturerSessionProvider(
      _FakeSessionRepository(),
      lecturerUser,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: sessionProvider,
        child: const MaterialApp(home: LegacySessionArchiveScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sesi Lama'), findsOneWidget);
    expect(find.text('Sesi sebelum kelas'), findsOneWidget);
    expect(find.text('Baca saja'), findsOneWidget);
    expect(find.text('Buka Sesi'), findsNothing);
    expect(find.text('Tutup Sesi'), findsNothing);
  });
}

// Keep providers below Navigator, matching the real role shell's scope.
Widget _roleRoute(Widget screen) => MaterialApp(
  home: MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) =>
            LecturerClassProvider(_FakeClassRepository(), lecturerUser),
      ),
      ChangeNotifierProvider(
        create: (_) =>
            LecturerSessionProvider(_FakeSessionRepository(), lecturerUser),
      ),
    ],
    child: screen,
  ),
);

class _FakeClassRepository implements ClassRepository {
  @override
  Future<ClassModel> createClass({
    required String lecturerId,
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  }) async => classModel;

  @override
  Future<JoinClassResult> joinClass({
    required UserModel student,
    required String code,
  }) async => JoinClassResult.joined;

  @override
  Future<void> setMemberActive({
    required String lecturerId,
    required String classId,
    required String studentId,
    required bool active,
  }) async {}

  @override
  Stream<List<ClassModel>> watchLecturerClasses(String lecturerId) =>
      Stream.value(const [classModel]);

  @override
  Stream<List<ClassMemberModel>> watchMembers(String classId) =>
      Stream.value(const []);

  @override
  Stream<List<ClassModel>> watchStudentClasses(String studentId) =>
      Stream.value(const []);
}

class _FakeSessionRepository implements SessionRepository {
  static const legacySession = SessionModel(
    sessionId: 'lama1',
    judulSesi: 'Sesi sebelum kelas',
    informasiPertemuan: 'Arsip migrasi',
    lecturerId: 'dosen1',
    kodePresensi: 'OLD123',
    status: 'ditutup',
    waktuDibuat: 1,
  );

  @override
  Future<void> closeClassSession({
    required String lecturerId,
    required String sessionId,
  }) async {}

  @override
  Future<void> correctAttendance({
    required String lecturerId,
    required String sessionId,
    required String studentId,
    required String status,
  }) async {}

  @override
  Future<SessionModel> createClassSession({
    required String lecturerId,
    required String classId,
    required int nomorPertemuan,
    required String judulSesi,
    String informasiPertemuan = '',
  }) async => SessionModel(
    sessionId: 'sesi1',
    classId: classId,
    nomorPertemuan: nomorPertemuan,
    judulSesi: judulSesi,
    informasiPertemuan: informasiPertemuan,
    lecturerId: lecturerId,
    kodePresensi: 'ABC123',
    status: 'ditutup',
    waktuDibuat: 1,
  );

  @override
  Future<SessionModel?> findActiveSessionByCode(String code) async => null;

  @override
  Future<AttendanceSummary> getClassSummary(String classId) async =>
      const AttendanceSummary(hadir: 0, izin: 0, sakit: 0, alpha: 0);

  @override
  Future<List<Map<String, dynamic>>> getStudentHistory(
    String studentId,
  ) async => const [];

  @override
  Future<OpenSessionResult> openClassSession({
    required String lecturerId,
    required String sessionId,
  }) async => OpenSessionResult.opened;

  @override
  Future<AttendanceWriteResult> submitAttendance({
    required String code,
    required String studentId,
  }) async => AttendanceWriteResult.success;

  @override
  Stream<List<SessionModel>> watchClassSessions(String classId) =>
      Stream.value(const []);

  @override
  Stream<List<SessionModel>> watchLecturerSessions(String lecturerId) =>
      Stream.value(const []);

  @override
  Stream<List<SessionModel>> watchLegacySessions(String lecturerId) =>
      Stream.value(const [legacySession]);

  @override
  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId) =>
      Stream.value(const []);

  @override
  Stream<SessionModel?> watchSession(String sessionId) => Stream.value(null);

  @override
  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId) =>
      Stream.value(const []);
}
