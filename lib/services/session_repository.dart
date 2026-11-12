import '../models/attendance_model.dart';
import '../models/attendance_summary.dart';
import '../models/session_model.dart';
import '../models/session_participant_model.dart';

enum OpenSessionResult {
  opened,
  reopened,
  classAlreadyHasActiveSession,
  noParticipants,
}

enum AttendanceWriteResult {
  success,
  alreadyPresent,
  sessionInactive,
  invalidCode,
  notParticipant,
}

abstract class SessionRepository {
  Stream<List<SessionModel>> watchLecturerSessions(String lecturerId);

  Stream<List<SessionModel>> watchClassSessions(String classId);

  Stream<List<SessionModel>> watchLegacySessions(String lecturerId);

  Stream<SessionModel?> watchSession(String sessionId);

  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId);

  Future<SessionModel> createClassSession({
    required String lecturerId,
    required String classId,
    required int nomorPertemuan,
    required String judulSesi,
    String informasiPertemuan = '',
  });

  Future<OpenSessionResult> openClassSession({
    required String lecturerId,
    required String sessionId,
  });

  Future<void> closeClassSession({
    required String lecturerId,
    required String sessionId,
  });

  Future<SessionModel?> findActiveSessionByCode(String code);

  Future<AttendanceWriteResult> submitAttendance({
    required String code,
    required String studentId,
  });

  Future<void> correctAttendance({
    required String lecturerId,
    required String sessionId,
    required String studentId,
    required String status,
  });

  Future<List<Map<String, dynamic>>> getStudentHistory(String studentId);

  Future<AttendanceSummary> getClassSummary(String classId);

  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId);
}
