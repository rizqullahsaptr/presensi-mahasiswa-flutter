import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/attendance_model.dart';
import 'package:presensi_mahasiswa/models/class_member_model.dart';
import 'package:presensi_mahasiswa/services/session_service.dart';

void main() {
  const active = ClassMemberModel(
    classId: 'kelas1',
    studentId: 'mhs1',
    nama: 'Satu',
    identitas: 'M001',
    joinedAt: 1,
    status: 'aktif',
  );
  const inactive = ClassMemberModel(
    classId: 'kelas1',
    studentId: 'mhs2',
    nama: 'Dua',
    identitas: 'M002',
    joinedAt: 1,
    status: 'nonaktif',
  );

  test(
    'snapshot includes active members only and is stable after late join',
    () {
      final snapshot = selectSnapshotMembers([active, inactive]);
      final afterLateJoin = preserveExistingSnapshot(snapshot, [
        active,
        inactive,
        const ClassMemberModel(
          classId: 'kelas1',
          studentId: 'mhs3',
          nama: 'Tiga',
          identitas: 'M003',
          joinedAt: 2,
          status: 'aktif',
        ),
      ]);

      expect(snapshot.map((member) => member.studentId), ['mhs1']);
      expect(afterLateJoin.map((member) => member.studentId), ['mhs1']);
    },
  );

  test('recap derives Alpha only for closed sessions and exact totals', () {
    const hadir = AttendanceModel(
      sessionId: 'sesi1',
      studentId: 'mhs1',
      status: 'Hadir',
      waktuPresensi: 1,
    );
    final activeSummary = summarizeSessionAttendance(
      sessionActive: true,
      participantIds: const ['mhs1', 'mhs2'],
      attendanceByStudent: const {'mhs1': hadir},
    );
    final closedSummary = summarizeSessionAttendance(
      sessionActive: false,
      participantIds: const ['mhs1', 'mhs2'],
      attendanceByStudent: const {'mhs1': hadir},
    );

    expect(activeSummary.total, 1);
    expect(activeSummary.alpha, 0);
    expect(closedSummary.hadir, 1);
    expect(closedSummary.alpha, 1);
    expect(closedSummary.attendanceRate, 50);
  });
}
