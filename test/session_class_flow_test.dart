import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/attendance_model.dart';
import 'package:presensi_mahasiswa/models/attendance_summary.dart';
import 'package:presensi_mahasiswa/models/session_model.dart';
import 'package:presensi_mahasiswa/models/session_participant_model.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/session_provider.dart';
import 'package:presensi_mahasiswa/services/session_repository.dart';

const dosen = UserModel(
  uid: 'dosen1',
  nama: 'Dosen Satu',
  email: 'dosen@test.com',
  identitas: 'D001',
  role: 'dosen',
);

const mahasiswa = UserModel(
  uid: 'mhs1',
  nama: 'Mahasiswa Satu',
  email: 'mhs@test.com',
  identitas: 'M001',
  role: 'mahasiswa',
);

void main() {
  test('create session requires classId and positive nomorPertemuan', () async {
    final repo = FakeSessionRepository();
    final provider = LecturerSessionProvider(repo, dosen);

    expect(
      await provider.createClassSession(
        classId: '',
        nomorPertemuan: 0,
        judulSesi: 'Widget',
      ),
      isNull,
    );
    expect(provider.actionState, SessionActionState.invalidInput);
    expect(repo.createCalls, 0);
  });

  test(
    'open maps active-session conflict and empty roster distinctly',
    () async {
      final repo = FakeSessionRepository();
      final provider = LecturerSessionProvider(repo, dosen);

      repo.openResult = OpenSessionResult.classAlreadyHasActiveSession;
      expect(
        await provider.openClassSession('sesi1'),
        OpenSessionResult.classAlreadyHasActiveSession,
      );
      expect(provider.actionState, SessionActionState.activeSessionConflict);

      repo.openResult = OpenSessionResult.noParticipants;
      expect(
        await provider.openClassSession('sesi1'),
        OpenSessionResult.noParticipants,
      );
      expect(provider.actionState, SessionActionState.noParticipants);
    },
  );

  test(
    'student attendance maps outsider, duplicate, and timeout states',
    () async {
      final repo = FakeSessionRepository();
      final provider = StudentSessionProvider(
        repo,
        mahasiswa,
        operationTimeout: const Duration(milliseconds: 20),
      );

      repo.attendanceResult = AttendanceWriteResult.notParticipant;
      await provider.submitAttendance('ABC123');
      expect(provider.attendanceState, AttendanceFlowState.notParticipant);

      repo.attendanceResult = AttendanceWriteResult.alreadyPresent;
      await provider.submitAttendance('ABC123');
      expect(provider.attendanceState, AttendanceFlowState.alreadyPresent);

      repo.attendanceCompleter = Completer<AttendanceWriteResult>();
      await provider.submitAttendance('ABC123');
      expect(provider.attendanceState, AttendanceFlowState.recoverableError);
    },
  );
}

class FakeSessionRepository implements SessionRepository {
  int createCalls = 0;
  OpenSessionResult openResult = OpenSessionResult.opened;
  AttendanceWriteResult attendanceResult = AttendanceWriteResult.success;
  Completer<AttendanceWriteResult>? attendanceCompleter;

  @override
  Future<SessionModel> createClassSession({
    required String lecturerId,
    required String classId,
    required int nomorPertemuan,
    required String judulSesi,
    String informasiPertemuan = '',
  }) async {
    createCalls++;
    return SessionModel(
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
  }

  @override
  Future<OpenSessionResult> openClassSession({
    required String lecturerId,
    required String sessionId,
  }) async => openResult;

  @override
  Future<AttendanceWriteResult> submitAttendance({
    required String code,
    required String studentId,
  }) => attendanceCompleter?.future ?? Future.value(attendanceResult);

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
  Future<SessionModel?> findActiveSessionByCode(String code) async => null;
  @override
  Future<AttendanceSummary> getClassSummary(String classId) async =>
      const AttendanceSummary(hadir: 0, izin: 0, sakit: 0, alpha: 0);
  @override
  Future<List<Map<String, dynamic>>> getStudentHistory(
    String studentId,
  ) async => [];
  @override
  Stream<List<SessionModel>> watchClassSessions(String classId) =>
      const Stream.empty();
  @override
  Stream<List<SessionModel>> watchLecturerSessions(String lecturerId) =>
      const Stream.empty();
  @override
  Stream<List<SessionModel>> watchLegacySessions(String lecturerId) =>
      const Stream.empty();
  @override
  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId) =>
      const Stream.empty();
  @override
  Stream<SessionModel?> watchSession(String sessionId) => const Stream.empty();
  @override
  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId) =>
      const Stream.empty();
}
