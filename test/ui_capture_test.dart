import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:presensi_mahasiswa/models/attendance_model.dart';
import 'package:presensi_mahasiswa/models/attendance_summary.dart';
import 'package:presensi_mahasiswa/models/class_member_model.dart';
import 'package:presensi_mahasiswa/models/class_model.dart';
import 'package:presensi_mahasiswa/models/session_model.dart';
import 'package:presensi_mahasiswa/models/session_participant_model.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/auth_provider.dart';
import 'package:presensi_mahasiswa/providers/class_provider.dart';
import 'package:presensi_mahasiswa/providers/session_provider.dart';
import 'package:presensi_mahasiswa/screens/auth/login_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/class_detail_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/create_class_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/class_list_screen.dart';
import 'package:presensi_mahasiswa/screens/dosen/lecturer_dashboard_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/dashboard_mahasiswa_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/riwayat_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/join_class_sheet.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/class_detail_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/class_list_screen.dart';
import 'package:presensi_mahasiswa/screens/mahasiswa/detail_sesi_mahasiswa_screen.dart';
import 'package:presensi_mahasiswa/services/class_repository.dart';
import 'package:presensi_mahasiswa/services/session_service.dart';
import 'package:presensi_mahasiswa/theme/app_theme.dart';
import 'package:presensi_mahasiswa/widgets/floating_nav_bar.dart';

// Deterministic, invented demonstration records. These are NOT Firebase results.
const lecturer = UserModel(
  uid: 'demo-dosen',
  nama: 'Dr. Rina Pratama',
  email: 'rina@example.test',
  identitas: 'Dosen · IF-2026',
  role: 'dosen',
);
const student = UserModel(
  uid: 'demo-mahasiswa',
  nama: 'Alya Putri',
  email: 'alya@example.test',
  identitas: '2310114001',
  role: 'mahasiswa',
);
const active = SessionModel(
  sessionId: 'demo-sesi-1',
  classId: 'demo-kelas-1',
  nomorPertemuan: 5,
  judulSesi: 'Mobile Programming',
  informasiPertemuan: 'Pertemuan 5 · Flutter dan Firebase',
  lecturerId: 'demo-dosen',
  kodePresensi: 'AB3X7K',
  status: 'aktif',
  waktuDibuat: 1791158400000,
  waktuDibuka: 1791159000000,
);
const closed = SessionModel(
  sessionId: 'demo-sesi-2',
  classId: 'demo-kelas-1',
  nomorPertemuan: 4,
  judulSesi: 'Basis Data',
  informasiPertemuan: 'Pertemuan 4 · Query SQL',
  lecturerId: 'demo-dosen',
  kodePresensi: 'ZX8P2Q',
  status: 'ditutup',
  waktuDibuat: 1791072000000,
  waktuDibuka: 1791072600000,
  waktuDitutup: 1791076200000,
);
const demoClass = ClassModel(
  classId: 'demo-kelas-1',
  lecturerId: 'demo-dosen',
  namaMataKuliah: 'Mobile Programming',
  labelKelas: 'H',
  semester: 'Ganjil 2026/2027',
  deskripsi: 'Flutter dan Firebase',
  joinCode: 'KLS2H6',
  status: 'aktif',
  createdAt: 1790000000000,
  updatedAt: 1790000000000,
  activeSessionId: 'demo-sesi-1',
);
const roster = <AttendanceEntry>[
  AttendanceEntry(
    studentId: 'demo-mahasiswa',
    nama: 'Alya Putri',
    identitas: '2310114001',
    status: 'Hadir',
    hasCatatan: true,
  ),
  AttendanceEntry(
    studentId: 'demo-bima',
    nama: 'Bima Santoso',
    identitas: '2310114002',
    status: 'Izin',
    hasCatatan: true,
  ),
  AttendanceEntry(
    studentId: 'demo-citra',
    nama: 'Citra Rahma',
    identitas: '2310114003',
    status: 'Sakit',
    hasCatatan: true,
  ),
  AttendanceEntry(
    studentId: 'demo-dani',
    nama: 'Dani Saputra',
    identitas: '2310114004',
    status: 'Alpha',
    hasCatatan: false,
  ),
];

class CaptureSessionService extends SessionService {
  CaptureSessionService() : super.withReaderForTesting((_) async => null);

  ({String sessionId, String studentId, String status})? correction;

  @override
  Future<void> correctAttendance({
    required String lecturerId,
    required String sessionId,
    required String studentId,
    required String status,
  }) async {
    correction = (sessionId: sessionId, studentId: studentId, status: status);
  }

  // Stable stream identities prevent StreamBuilder resubscription loops.
  final _sessions = Stream<List<SessionModel>>.value([active, closed]);
  final _details = <String, Stream<SessionModel?>>{};
  final _rosters = <String, Stream<List<AttendanceEntry>>>{};
  final _classSessions = Stream<List<SessionModel>>.value([active, closed]);

  @override
  Stream<List<SessionModel>> streamSesiDosen(String lecturerId) => _sessions;

  @override
  Stream<SessionModel?> streamSesi(String sessionId) => _details.putIfAbsent(
    sessionId,
    () => Stream.value(sessionId == closed.sessionId ? closed : active),
  );

  @override
  Stream<List<AttendanceEntry>> streamKehadiranSesi(String sessionId) =>
      _rosters.putIfAbsent(sessionId, () => Stream.value(roster));

  @override
  Stream<List<SessionModel>> watchClassSessions(String classId) =>
      _classSessions;

  @override
  Stream<List<SessionModel>> watchLegacySessions(String lecturerId) =>
      Stream.value(const []);

  @override
  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId) =>
      Stream.value(roster);

  @override
  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId) =>
      Stream.value(
        roster
            .map(
              (entry) => SessionParticipantModel(
                sessionId: sessionId,
                studentId: entry.studentId,
                nama: entry.nama,
                identitas: entry.identitas,
                includedAt: 1790000000000,
              ),
            )
            .toList(),
      );

  @override
  Future<AttendanceSummary> getClassSummary(String classId) async =>
      const AttendanceSummary(hadir: 5, izin: 1, sakit: 1, alpha: 1);

  @override
  Future<List<Map<String, dynamic>>> getRiwayatMahasiswa(
    String studentId,
  ) async => [
    {
      'session': closed,
      'attendance': const AttendanceModel(
        sessionId: 'demo-sesi-2',
        studentId: 'demo-mahasiswa',
        status: 'Hadir',
        waktuPresensi: 1791073500000,
      ),
    },
    {
      'session': active,
      'attendance': const AttendanceModel(
        sessionId: 'demo-sesi-1',
        studentId: 'demo-mahasiswa',
        status: 'Izin',
        waktuPresensi: 1791159900000,
      ),
    },
  ];

  @override
  Future<SessionModel?> cariSesiDenganKode(String kode) async =>
      kode == active.kodePresensi ? active : null;

  @override
  Future<String> presensi({
    required String kodeInput,
    required String studentId,
  }) async => 'berhasil';

  @override
  Future<List<Map<String, dynamic>>> getStudentHistory(
    String studentId,
  ) async => (await getRiwayatMahasiswa(studentId))
      .map(
        (item) => {
          ...item,
          'displayStatus': (item['attendance'] as AttendanceModel).status,
        },
      )
      .toList();
}

class CaptureClassRepository implements ClassRepository {
  final _classes = Stream<List<ClassModel>>.value(const [demoClass]);
  final _members = Stream<List<ClassMemberModel>>.value(const [
    ClassMemberModel(
      classId: 'demo-kelas-1',
      studentId: 'demo-mahasiswa',
      nama: 'Alya Putri',
      identitas: '2310114001',
      joinedAt: 1790000000000,
      status: 'aktif',
    ),
    ClassMemberModel(
      classId: 'demo-kelas-1',
      studentId: 'demo-bima',
      nama: 'Bima Santoso',
      identitas: '2310114002',
      joinedAt: 1790000000000,
      status: 'aktif',
    ),
  ]);

  @override
  Stream<List<ClassModel>> watchLecturerClasses(String lecturerId) => _classes;

  @override
  Stream<List<ClassMemberModel>> watchMembers(String classId) => _members;

  @override
  Stream<List<ClassModel>> watchStudentClasses(String studentId) =>
      Stream.value(const [demoClass]);

  @override
  Future<ClassModel> createClass({
    required String lecturerId,
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  }) async => demoClass;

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
}

// LoginScreen reads AuthProvider, but constructing AuthService contacts Firebase.
// Implement its UI-facing contract here instead of initializing Firebase.
class CaptureAuthProvider extends ChangeNotifier implements AuthProvider {
  @override
  AuthStatus get status => AuthStatus.unauthenticated;
  @override
  UserModel? get user => null;
  @override
  String? get errorMessage => null;
  @override
  bool get isLoading => false;
  @override
  Future<void> login(String email, String password) async {}
  @override
  Future<void> logout() async {}
}

Future<void> loadCaptureFonts() async {
  // flutter_test uses Ahem by default; load real Flutter text and icon fonts.
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? 'C:/src/flutter/flutter';
  final fonts = <(String, String)>[
    (
      'Roboto',
      '$sdk/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/Roboto/Roboto-Regular.ttf',
    ),
    (
      'MaterialIcons',
      '$sdk/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/MaterialIcons-Regular.otf',
    ),
  ];
  for (final (family, path) in fonts) {
    final loader = FontLoader(family);
    final data = File(path).readAsBytesSync();
    loader.addFont(
      Future.value(ByteData.sublistView(Uint8List.fromList(data))),
    );
    await loader.load();
  }
}

void main() {
  final captures = <(String, String)>[
    ('01-login', 'PresensiIN'),
    ('02-lecturer-dashboard', 'Kelola kelas dan kehadiran dari satu tempat.'),
    ('03-session-form', 'Mata kuliah'),
    ('04-active-detail-code', 'AB3X7K'),
    ('05-attendance-roster-status', 'Kehadiran • Pertemuan 5'),
    ('06-student-dashboard', 'Aktivitas terakhir'),
    ('07-code-entry', 'Masukkan kode sesi'),
    ('08-history', 'Riwayat Kehadiran'),
    ('09-closed-detail', 'Ditutup'),
    ('10-validation', 'Kode presensi tidak boleh kosong'),
    ('11-join-class', 'Gabung kelas'),
    ('12-class-detail', 'Tentang kelas'),
    ('13-student-session', 'Presensi Sekarang'),
    ('14-attendance-success', 'Presensi Berhasil!'),
    ('15-code-error', 'Kode Tidak Ditemukan'),
    ('16-student-classes', '1 dari 2 hadir'),
    ('17-attendance-status-menu', 'Kehadiran • Pertemuan 5'),
    ('18-class-tab-pressed', 'Pertemuan'),
    ('19-lecturer-profile-menu', 'Dr. Rina Pratama'),
    ('20-student-profile-menu', 'Alya Putri'),
    ('21-lecturer-classes', 'Kelas Saya'),
  ];
  for (final (name, visibleText) in captures) {
    testWidgets('render production widget: $name', (tester) async {
      final previousShadows = debugDisableShadows;
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = previousShadows);
      await loadCaptureFonts();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final service = CaptureSessionService();
      final lecturerClass = LecturerClassProvider(
        CaptureClassRepository(),
        lecturer,
      );
      final lecturerSession = LecturerSessionProvider(service, lecturer);
      final mahasiswa = MahasiswaProvider(service, student);
      final auth = CaptureAuthProvider();
      final key = GlobalKey();

      Widget child;
      switch (name) {
        case '01-login':
          child = ChangeNotifierProvider<AuthProvider>.value(
            value: auth,
            child: const LoginScreen(),
          );
        case '02-lecturer-dashboard':
        case '19-lecturer-profile-menu':
          child = MultiProvider(
            providers: [
              ChangeNotifierProvider<LecturerClassProvider>.value(
                value: lecturerClass,
              ),
              ChangeNotifierProvider<LecturerSessionProvider>.value(
                value: lecturerSession,
              ),
              ChangeNotifierProvider<AuthProvider>.value(value: auth),
            ],
            child: const LecturerDashboardScreen(user: lecturer),
          );
        case '21-lecturer-classes':
          child = ChangeNotifierProvider<LecturerClassProvider>.value(
            value: lecturerClass,
            child: const LecturerClassListScreen(),
          );
        case '03-session-form':
          child = ChangeNotifierProvider<LecturerClassProvider>.value(
            value: lecturerClass,
            child: const CreateClassScreen(),
          );
        case '04-active-detail-code':
        case '05-attendance-roster-status':
        case '17-attendance-status-menu':
        case '18-class-tab-pressed':
          child = MultiProvider(
            providers: [
              ChangeNotifierProvider<LecturerClassProvider>.value(
                value: lecturerClass,
              ),
              ChangeNotifierProvider<LecturerSessionProvider>.value(
                value: lecturerSession,
              ),
            ],
            child: const LecturerClassDetailScreen(
              classModel: demoClass,
              initialTab: 1,
            ),
          );
        case '06-student-dashboard':
        case '20-student-profile-menu':
        case '07-code-entry':
        case '10-validation':
        case '15-code-error':
          child = ChangeNotifierProvider<MahasiswaProvider>.value(
            value: mahasiswa,
            child: const DashboardMahasiswaScreen(user: student),
          );
        case '08-history':
          child = ChangeNotifierProvider<MahasiswaProvider>.value(
            value: mahasiswa,
            child: const RiwayatScreen(user: student),
          );
        case '11-join-class':
          child = ChangeNotifierProvider(
            create: (_) =>
                StudentClassProvider(CaptureClassRepository(), student),
            child: const Scaffold(
              body: SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: JoinClassSheet(),
                ),
              ),
            ),
          );
        case '16-student-classes':
          child = MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) =>
                    StudentClassProvider(CaptureClassRepository(), student),
              ),
              ChangeNotifierProvider(
                create: (_) => StudentSessionProvider(service, student),
              ),
            ],
            child: const StudentClassListScreen(),
          );
        case '12-class-detail':
          child = const StudentClassDetailScreen(classModel: demoClass);
        case '13-student-session':
        case '14-attendance-success':
          child = ChangeNotifierProvider<MahasiswaProvider>.value(
            value: mahasiswa,
            child: const DetailSesiMahasiswaScreen(
              session: active,
              kode: 'AB3X7K',
            ),
          );
        default:
          child = MultiProvider(
            providers: [
              ChangeNotifierProvider<LecturerClassProvider>.value(
                value: lecturerClass,
              ),
              ChangeNotifierProvider<LecturerSessionProvider>.value(
                value: lecturerSession,
              ),
            ],
            child: const LecturerClassDetailScreen(
              classModel: demoClass,
              initialTab: 1,
            ),
          );
      }

      if (name == '06-student-dashboard' || name == '20-student-profile-menu') {
        child = Scaffold(
          body: child,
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
              FloatingNavDestination(
                icon: Icons.history_outlined,
                label: 'Riwayat',
              ),
            ],
          ),
        );
      }

      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: AppTheme.theme.copyWith(
              textTheme: AppTheme.theme.textTheme.apply(fontFamily: 'Roboto'),
              primaryTextTheme: AppTheme.theme.primaryTextTheme.apply(
                fontFamily: 'Roboto',
              ),
            ),
            home: child,
            debugShowCheckedModeBanner: false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));
      TestGesture? heldPress;
      if (name == '19-lecturer-profile-menu' ||
          name == '20-student-profile-menu') {
        await tester.tap(find.byTooltip('Profil dan keluar'));
        await tester.pumpAndSettle();
      }
      if (name == '18-class-tab-pressed') {
        heldPress = await tester.startGesture(
          tester.getCenter(find.text('Peserta')),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (name == '14-attendance-success') {
        await tester.tap(find.text('Presensi Sekarang'));
        await tester.pumpAndSettle();
      } else if (name == '05-attendance-roster-status' ||
          name == '17-attendance-status-menu') {
        await tester.tap(find.byTooltip('Kelola Kehadiran').first);
        await tester.pumpAndSettle();
        if (name == '17-attendance-status-menu') {
          final trigger = find.widgetWithText(TextButton, 'Hadir').first;
          final triggerRect = tester.getRect(trigger);
          await tester.tap(trigger);
          await tester.pumpAndSettle();
          expect(find.byType(MenuItemButton), findsNWidgets(4));
          final optionRect = tester.getRect(find.byType(MenuItemButton).first);
          expect(optionRect.right, lessThanOrEqualTo(triggerRect.right));
          expect(triggerRect.right - optionRect.right, lessThan(12));
          expect(optionRect.left, greaterThanOrEqualTo(20));
          expect(optionRect.right, lessThanOrEqualTo(370));
        }
      } else if (name == '15-code-error') {
        await tester.tap(find.text('Masukkan kode'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'XXXXXX');
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
      } else if (name == '07-code-entry') {
        await tester.tap(find.text('Masukkan kode'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), 'AB3X7K');
        await tester.pump();
      } else if (name == '10-validation') {
        await tester.tap(find.text('Masukkan kode'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();
      }
      expect(find.text(visibleText), findsWidgets);
      if (name == '10-validation') {
        final error = tester.getRect(find.text(visibleText));
        expect(error.top, lessThan(844));
        expect(error.bottom, lessThan(844));
      }
      expect(tester.takeException(), isNull);
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      expect(boundary.size, const Size(390, 844));
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        expect(bytes, isNotNull);
        final images = Directory('deliverables/screenshots')
          ..createSync(recursive: true);
        File('${images.path}/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
      debugPrint('CAPTURED $name');
      if (name == '19-lecturer-profile-menu' ||
          name == '20-student-profile-menu') {
        await tester.tap(find.text('Keluar'));
        await tester.pumpAndSettle();
        expect(find.text('Yakin ingin keluar dari aplikasi?'), findsOneWidget);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(find.text('Profil'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      if (name == '17-attendance-status-menu') {
        await tester.tap(find.widgetWithText(MenuItemButton, 'Izin'));
        await tester.pumpAndSettle();
        expect(service.correction, (
          sessionId: active.sessionId,
          studentId: student.uid,
          status: 'Izin',
        ));
        expect(find.byType(MenuItemButton), findsNothing);
        expect(tester.takeException(), isNull);
      }
      if (heldPress != null) {
        await heldPress.up();
        await tester.pumpAndSettle();
        expect(find.text('Kode gabung kelas'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      debugDisableShadows = previousShadows;
    });
  }
}
