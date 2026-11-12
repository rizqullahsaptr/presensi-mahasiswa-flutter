import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/attendance_model.dart';
import 'package:presensi_mahasiswa/models/attendance_summary.dart';
import 'package:presensi_mahasiswa/models/class_member_model.dart';
import 'package:presensi_mahasiswa/models/class_model.dart';
import 'package:presensi_mahasiswa/models/session_model.dart';
import 'package:presensi_mahasiswa/models/session_participant_model.dart';

void main() {
  test('ClassModel round-trips every persisted field', () {
    const original = ClassModel(
      classId: 'kelas-1',
      lecturerId: 'dosen-1',
      namaMataKuliah: 'Mobile Programming',
      labelKelas: 'H',
      semester: 'Ganjil 2026/2027',
      deskripsi: 'Kelas teori dan praktik Flutter',
      joinCode: 'ABC123',
      status: 'aktif',
      createdAt: 1000,
      updatedAt: 2000,
      activeSessionId: 'sesi-12',
    );

    final map = original.toMap();
    final restored = ClassModel.fromMap(original.classId, map);

    expect(map, {
      'lecturerId': 'dosen-1',
      'namaMataKuliah': 'Mobile Programming',
      'labelKelas': 'H',
      'semester': 'Ganjil 2026/2027',
      'deskripsi': 'Kelas teori dan praktik Flutter',
      'joinCode': 'ABC123',
      'status': 'aktif',
      'createdAt': 1000,
      'updatedAt': 2000,
      'activeSessionId': 'sesi-12',
    });
    expect(restored.classId, original.classId);
    expect(restored.namaMataKuliah, original.namaMataKuliah);
    expect(restored.activeSessionId, original.activeSessionId);
    expect(restored.isActive, isTrue);
  });

  test('ClassMemberModel and SessionParticipantModel round-trip identity', () {
    const member = ClassMemberModel(
      classId: 'kelas-1',
      studentId: 'mhs-1',
      nama: 'Putra',
      identitas: '240605110102',
      joinedAt: 1000,
      status: 'aktif',
    );
    const participant = SessionParticipantModel(
      sessionId: 'sesi-1',
      studentId: 'mhs-1',
      nama: 'Putra',
      identitas: '240605110102',
      includedAt: 2000,
    );

    final restoredMember = ClassMemberModel.fromMap(
      member.classId,
      member.studentId,
      member.toMap(),
    );
    final restoredParticipant = SessionParticipantModel.fromMap(
      participant.sessionId,
      participant.studentId,
      participant.toMap(),
    );

    expect(restoredMember.nama, 'Putra');
    expect(restoredMember.isActive, isTrue);
    expect(restoredParticipant.identitas, '240605110102');
    expect(restoredParticipant.includedAt, 2000);
  });

  test('SessionModel without classId is legacy', () {
    final session = SessionModel.fromMap('lama-1', {
      'judulSesi': 'Sesi lama',
      'informasiPertemuan': '',
      'lecturerId': 'dosen-1',
      'kodePresensi': 'LEGACY',
      'status': 'ditutup',
      'waktuDibuat': 1000,
    });

    expect(session.isLegacy, isTrue);
    expect(session.classId, isNull);
    expect(session.nomorPertemuan, isNull);
  });

  test('SessionModel with classId and nomorPertemuan is not legacy', () {
    final session = SessionModel.fromMap('baru-1', {
      'classId': 'kelas-1',
      'nomorPertemuan': 12,
      'judulSesi': 'Stateful Widget',
      'informasiPertemuan': '',
      'lecturerId': 'dosen-1',
      'kodePresensi': 'ABC123',
      'status': 'aktif',
      'waktuDibuat': 1000,
    });

    expect(session.isLegacy, isFalse);
    expect(session.toMap()['classId'], 'kelas-1');
    expect(session.toMap()['nomorPertemuan'], 12);
  });

  test('active session without record resolves to Belum presensi', () {
    expect(
      resolveDisplayStatus(sessionActive: true, attendance: null),
      'Belum presensi',
    );
  });

  test('closed session without record resolves to Alpha', () {
    expect(
      resolveDisplayStatus(sessionActive: false, attendance: null),
      'Alpha',
    );
  });

  test('stored attendance status wins over derived status', () {
    const attendance = AttendanceModel(
      sessionId: 'sesi-1',
      studentId: 'mhs-1',
      status: 'Izin',
      waktuPresensi: 1000,
      updatedBy: 'dosen-1',
      updatedAt: 2000,
    );

    expect(
      resolveDisplayStatus(sessionActive: true, attendance: attendance),
      'Izin',
    );
    expect(attendance.toMap()['updatedBy'], 'dosen-1');
    expect(attendance.toMap()['updatedAt'], 2000);
  });

  test('AttendanceSummary calculates exact counts and percentage', () {
    final summary = AttendanceSummary.fromStatuses([
      'Hadir',
      'Hadir',
      'Izin',
      'Sakit',
      'Alpha',
    ]);

    expect(summary.hadir, 2);
    expect(summary.izin, 1);
    expect(summary.sakit, 1);
    expect(summary.alpha, 1);
    expect(summary.total, 5);
    expect(summary.attendanceRate, 40.0);
  });

  test('AttendanceSummary returns zero rate for an empty roster', () {
    final summary = AttendanceSummary.fromStatuses(const []);

    expect(summary.total, 0);
    expect(summary.attendanceRate, 0.0);
  });
}
