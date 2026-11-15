import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/session_model.dart';
import '../models/attendance_model.dart';
import '../models/attendance_summary.dart';
import '../models/class_member_model.dart';
import '../models/session_participant_model.dart';
import '../models/user_model.dart';
import '../utils/code_generator.dart';
import 'session_repository.dart';

List<ClassMemberModel> selectSnapshotMembers(
  Iterable<ClassMemberModel> members,
) => List.unmodifiable(members.where((member) => member.isActive));

List<ClassMemberModel> preserveExistingSnapshot(
  List<ClassMemberModel> existing,
  Iterable<ClassMemberModel> currentMembers,
) => existing.isNotEmpty
    ? List.unmodifiable(existing)
    : selectSnapshotMembers(currentMembers);

AttendanceSummary summarizeSessionAttendance({
  required bool sessionActive,
  required Iterable<String> participantIds,
  required Map<String, AttendanceModel> attendanceByStudent,
}) {
  final statuses = <String>[];
  for (final studentId in participantIds) {
    final attendance = attendanceByStudent[studentId];
    if (attendance != null) {
      statuses.add(attendance.status);
    } else if (!sessionActive) {
      statuses.add('Alpha');
    }
  }
  return AttendanceSummary.fromStatuses(statuses);
}

class SessionService implements SessionRepository {
  late final FirebaseDatabase _db;
  final Future<Object?> Function(String path)? _readForTesting;
  final Stream<Object?> Function(String path)? _watchRosterForTesting;

  SessionService()
    : _readForTesting = null,
      _watchRosterForTesting = null,
      _db = FirebaseDatabase.instance;

  @visibleForTesting
  SessionService.withReaderForTesting(
    Future<Object?> Function(String path) read,
  ) : _readForTesting = read,
      _watchRosterForTesting = null;

  @visibleForTesting
  SessionService.withRosterSourcesForTesting(
    Stream<Object?> Function(String path) watch,
  ) : _watchRosterForTesting = watch,
      _readForTesting = null;

  Stream<Object?> _watchRoster(String path) {
    if (_watchRosterForTesting != null) return _watchRosterForTesting(path);
    if (path == 'users') {
      return _db
          .ref('users')
          .orderByChild('role')
          .equalTo('mahasiswa')
          .onValue
          .map((event) => event.snapshot.value);
    }
    return _db.ref(path).onValue.map((event) => event.snapshot.value);
  }

  Future<Object?> _readValue(String path) async {
    if (_readForTesting != null) return _readForTesting(path);
    final snapshot = await _db.ref(path).get();
    return snapshot.value;
  }

  @override
  Stream<List<SessionModel>> watchLecturerSessions(String lecturerId) =>
      streamSesiDosen(lecturerId);

  @override
  Stream<List<SessionModel>> watchClassSessions(String classId) {
    return _db
        .ref('sessions')
        .orderByChild('classId')
        .equalTo(classId)
        .onValue
        .map((event) => _parseSessions(event.snapshot.value));
  }

  @override
  Stream<List<SessionModel>> watchLegacySessions(String lecturerId) {
    return streamSesiDosen(
      lecturerId,
    ).map((sessions) => sessions.where((session) => session.isLegacy).toList());
  }

  @override
  Stream<SessionModel?> watchSession(String sessionId) => streamSesi(sessionId);

  @override
  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId) {
    return _db.ref('sessionParticipants/$sessionId').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <SessionParticipantModel>[];
      final participants = value.entries.map((entry) {
        return SessionParticipantModel.fromMap(
          sessionId,
          entry.key.toString(),
          Map<dynamic, dynamic>.from(entry.value as Map),
        );
      }).toList();
      participants.sort((a, b) => a.nama.compareTo(b.nama));
      return participants;
    });
  }

  @override
  Future<SessionModel> createClassSession({
    required String lecturerId,
    required String classId,
    required int nomorPertemuan,
    required String judulSesi,
    String informasiPertemuan = '',
  }) async {
    if (classId.trim().isEmpty ||
        nomorPertemuan <= 0 ||
        judulSesi.trim().isEmpty) {
      throw ArgumentError('Kelas, nomor pertemuan, dan judul wajib valid.');
    }
    final ref = _db.ref('sessions').push();
    final now = DateTime.now().millisecondsSinceEpoch;
    final session = SessionModel(
      sessionId: ref.key!,
      classId: classId,
      nomorPertemuan: nomorPertemuan,
      judulSesi: judulSesi.trim(),
      informasiPertemuan: informasiPertemuan.trim(),
      lecturerId: lecturerId,
      kodePresensi: CodeGenerator.generate(),
      status: 'ditutup',
      waktuDibuat: now,
    );
    await ref.set(session.toMap());
    return session;
  }

  @override
  Future<OpenSessionResult> openClassSession({
    required String lecturerId,
    required String sessionId,
  }) async {
    final session = await _getSession(sessionId);
    if (session == null) throw StateError('Sesi tidak ditemukan.');
    if (session.isLegacy) {
      throw UnsupportedError('Sesi lama hanya dapat dibaca.');
    }
    if (session.lecturerId != lecturerId) {
      throw StateError('Sesi bukan milik dosen ini.');
    }

    final classId = session.classId!;
    final classSnapshot = await _db.ref('classes/$classId').get();
    final activeSessionId = classSnapshot.child('activeSessionId').value;
    if (activeSessionId != null && activeSessionId != sessionId) {
      return OpenSessionResult.classAlreadyHasActiveSession;
    }

    final participantRef = _db.ref('sessionParticipants/$sessionId');
    final existingParticipants = await participantRef.get();
    final isReopen = existingParticipants.exists;
    Map<dynamic, dynamic> participantData;
    if (isReopen) {
      participantData = Map<dynamic, dynamic>.from(
        existingParticipants.value as Map,
      );
    } else {
      final memberSnapshot = await _db.ref('classMembers/$classId').get();
      final memberValue = memberSnapshot.value;
      if (memberValue is! Map) return OpenSessionResult.noParticipants;
      final members = memberValue.entries.map((entry) {
        return ClassMemberModel.fromMap(
          classId,
          entry.key.toString(),
          Map<dynamic, dynamic>.from(entry.value as Map),
        );
      });
      final selected = selectSnapshotMembers(members);
      if (selected.isEmpty) return OpenSessionResult.noParticipants;
      final includedAt = DateTime.now().millisecondsSinceEpoch;
      participantData = {
        for (final member in selected)
          member.studentId: {
            'nama': member.nama,
            'identitas': member.identitas,
            'includedAt': includedAt,
          },
      };
    }

    final classRef = _db.ref('classes/$classId/activeSessionId');
    final classClaim = await classRef.runTransaction((current) {
      if (current == null || current == sessionId) {
        return Transaction.success(sessionId);
      }
      return Transaction.abort();
    });
    if (!classClaim.committed) {
      return OpenSessionResult.classAlreadyHasActiveSession;
    }

    final codeRef = _db.ref('activeSessionCodes/${session.kodePresensi}');
    final codeClaim = await codeRef.runTransaction((current) {
      if (current == null) {
        return Transaction.success({
          'sessionId': sessionId,
          'lecturerId': lecturerId,
        });
      }
      if (current is Map && current['sessionId'] == sessionId) {
        return Transaction.success(current);
      }
      return Transaction.abort();
    });
    if (!codeClaim.committed) {
      await _releaseClassClaim(classRef, sessionId);
      throw StateError('Kode sesi aktif sedang digunakan.');
    }

    try {
      if (!isReopen) {
        // Writes must target each participant: write permission is scoped to
        // sessionParticipants/{sessionId}/{studentId}, not the whole roster.
        await participantRef.update(Map<String, Object?>.from(participantData));
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      final updates = <String, Object?>{
        'sessions/$sessionId/status': 'aktif',
        'sessions/$sessionId/kodePresensiAktif': session.kodePresensi,
        'sessions/$sessionId/waktuDibuka': now,
        'sessions/$sessionId/waktuDitutup': null,
      };
      for (final studentId in participantData.keys.map((key) => '$key')) {
        updates['users/$studentId/participantSessionIds/$sessionId'] = true;
        updates['users/$studentId/activeSessionIds/$sessionId'] = true;
      }
      await _db.ref().update(updates);
      return isReopen ? OpenSessionResult.reopened : OpenSessionResult.opened;
    } catch (_) {
      await _releaseCodeClaim(codeRef, sessionId);
      await _releaseClassClaim(classRef, sessionId);
      rethrow;
    }
  }

  @override
  Future<void> closeClassSession({
    required String lecturerId,
    required String sessionId,
  }) async {
    final session = await _getSession(sessionId);
    if (session == null) throw StateError('Sesi tidak ditemukan.');
    if (session.isLegacy) {
      throw UnsupportedError('Sesi lama hanya dapat dibaca.');
    }
    if (session.lecturerId != lecturerId) {
      throw StateError('Sesi bukan milik dosen ini.');
    }
    final participants = await _db.ref('sessionParticipants/$sessionId').get();
    final participantIds = participants.value is Map
        ? (participants.value as Map).keys.map((key) => '$key')
        : const Iterable<String>.empty();
    final updates = <String, Object?>{
      'sessions/$sessionId/status': 'ditutup',
      'sessions/$sessionId/kodePresensiAktif': null,
      'sessions/$sessionId/waktuDitutup': DateTime.now().millisecondsSinceEpoch,
      'classes/${session.classId}/activeSessionId': null,
      'activeSessionCodes/${session.kodePresensi}': null,
    };
    for (final studentId in participantIds) {
      updates['users/$studentId/activeSessionIds/$sessionId'] = null;
    }
    await _db.ref().update(updates);
  }

  @override
  Future<SessionModel?> findActiveSessionByCode(String code) async {
    final normalized = CodeGenerator.normalize(code);
    if (!CodeGenerator.isValid(normalized)) return null;
    final codeSnapshot = await _db.ref('activeSessionCodes/$normalized').get();
    if (!codeSnapshot.exists || codeSnapshot.value is! Map) return null;
    final sessionId = (codeSnapshot.value as Map)['sessionId'] as String?;
    if (sessionId == null) return null;
    final session = await _getSession(sessionId);
    return session?.isAktif == true ? session : null;
  }

  @override
  Future<AttendanceWriteResult> submitAttendance({
    required String code,
    required String studentId,
  }) async {
    final normalized = CodeGenerator.normalize(code);
    if (!CodeGenerator.isValid(normalized)) {
      return AttendanceWriteResult.invalidCode;
    }
    final codeSnapshot = await _db.ref('activeSessionCodes/$normalized').get();
    if (!codeSnapshot.exists || codeSnapshot.value is! Map) {
      return AttendanceWriteResult.invalidCode;
    }
    final sessionId = (codeSnapshot.value as Map)['sessionId'] as String?;
    if (sessionId == null) return AttendanceWriteResult.invalidCode;
    final participant = await _db
        .ref('sessionParticipants/$sessionId/$studentId')
        .get();
    if (!participant.exists) return AttendanceWriteResult.notParticipant;
    final session = await _getSession(sessionId);
    if (session == null || !session.isAktif) {
      return AttendanceWriteResult.sessionInactive;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final result = await _db
        .ref('attendance/$sessionId/$studentId')
        .runTransaction((current) {
          if (current != null) return Transaction.abort();
          return Transaction.success({
            'sessionId': sessionId,
            'studentId': studentId,
            'status': 'Hadir',
            'waktuPresensi': now,
          });
        });
    if (!result.committed) return AttendanceWriteResult.alreadyPresent;
    await _db.ref('users/$studentId/attendanceSessionIds/$sessionId').set(true);
    return AttendanceWriteResult.success;
  }

  @override
  Future<void> correctAttendance({
    required String lecturerId,
    required String sessionId,
    required String studentId,
    required String status,
  }) async {
    final session = await _getSession(sessionId);
    if (session == null || session.isLegacy) {
      throw UnsupportedError('Sesi lama tidak dapat dikoreksi.');
    }
    final participant = await _db
        .ref('sessionParticipants/$sessionId/$studentId')
        .get();
    if (!participant.exists) throw StateError('Mahasiswa bukan peserta sesi.');
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.ref('attendance/$sessionId/$studentId').update({
      'sessionId': sessionId,
      'studentId': studentId,
      'status': status,
      'waktuPresensi': now,
      'updatedBy': lecturerId,
      'updatedAt': now,
    });
    await _db.ref('users/$studentId/attendanceSessionIds/$sessionId').set(true);
  }

  @override
  Future<List<Map<String, dynamic>>> getStudentHistory(String studentId) async {
    final sessionIds = <String>{};
    for (final indexName in ['participantSessionIds', 'attendanceSessionIds']) {
      final value = await _readValue('users/$studentId/$indexName');
      if (value is Map) sessionIds.addAll(value.keys.map((key) => '$key'));
    }

    final result = <Map<String, dynamic>>[];
    for (final sessionId in sessionIds) {
      final sessionValue = await _readValue('sessions/$sessionId');
      if (sessionValue is! Map) continue;
      final session = SessionModel.fromMap(
        sessionId,
        Map<dynamic, dynamic>.from(sessionValue),
      );
      final attendanceValue = await _readValue(
        'attendance/$sessionId/$studentId',
      );
      final attendance = attendanceValue is Map
          ? AttendanceModel.fromMap(
              sessionId,
              studentId,
              Map<dynamic, dynamic>.from(attendanceValue),
            )
          : null;
      result.add({
        'session': session,
        'attendance': attendance,
        'displayStatus': resolveDisplayStatus(
          sessionActive: session.isAktif,
          attendance: attendance,
        ),
      });
    }
    result.sort((a, b) {
      final first = (a['session'] as SessionModel).waktuDibuat;
      final second = (b['session'] as SessionModel).waktuDibuat;
      return second.compareTo(first);
    });
    return result;
  }

  @override
  Future<AttendanceSummary> getClassSummary(String classId) async {
    final sessionsSnapshot = await _db
        .ref('sessions')
        .orderByChild('classId')
        .equalTo(classId)
        .get();
    final sessions = _parseSessions(sessionsSnapshot.value);
    final statuses = <String>[];
    for (final session in sessions.where((item) => !item.isAktif)) {
      final participants = await _db
          .ref('sessionParticipants/${session.sessionId}')
          .get();
      if (participants.value is! Map) continue;
      final attendance = await _db.ref('attendance/${session.sessionId}').get();
      final attendanceMap = attendance.value is Map
          ? Map<dynamic, dynamic>.from(attendance.value as Map)
          : <dynamic, dynamic>{};
      for (final studentId in (participants.value as Map).keys) {
        final value = attendanceMap[studentId];
        statuses.add(
          value is Map ? (value['status'] as String? ?? 'Alpha') : 'Alpha',
        );
      }
    }
    return AttendanceSummary.fromStatuses(statuses);
  }

  @override
  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId) {
    late final StreamController<List<AttendanceEntry>> controller;
    StreamSubscription<DatabaseEvent>? participantsSubscription;
    StreamSubscription<DatabaseEvent>? attendanceSubscription;
    StreamSubscription<DatabaseEvent>? sessionSubscription;
    Object? participantsValue;
    Object? attendanceValue;
    bool? sessionActive;

    void emit() {
      if (sessionActive == null) return;
      final participants = participantsValue is Map
          ? Map<dynamic, dynamic>.from(participantsValue as Map)
          : <dynamic, dynamic>{};
      final attendance = attendanceValue is Map
          ? Map<dynamic, dynamic>.from(attendanceValue as Map)
          : <dynamic, dynamic>{};
      final entries = participants.entries.map((entry) {
        final profile = Map<dynamic, dynamic>.from(entry.value as Map);
        final record = attendance[entry.key];
        final model = record is Map
            ? AttendanceModel.fromMap(
                sessionId,
                entry.key.toString(),
                Map<dynamic, dynamic>.from(record),
              )
            : null;
        return AttendanceEntry(
          studentId: entry.key.toString(),
          nama: profile['nama'] as String? ?? '',
          identitas: profile['identitas'] as String? ?? '',
          status: resolveDisplayStatus(
            sessionActive: sessionActive!,
            attendance: model,
          ),
          hasCatatan: model != null,
        );
      }).toList();
      entries.sort((a, b) => a.nama.compareTo(b.nama));
      controller.add(entries);
    }

    controller = StreamController<List<AttendanceEntry>>(
      onListen: () {
        participantsSubscription = _db
            .ref('sessionParticipants/$sessionId')
            .onValue
            .listen((event) {
              participantsValue = event.snapshot.value;
              emit();
            }, onError: controller.addError);
        attendanceSubscription = _db
            .ref('attendance/$sessionId')
            .onValue
            .listen((event) {
              attendanceValue = event.snapshot.value;
              emit();
            }, onError: controller.addError);
        sessionSubscription = _db.ref('sessions/$sessionId').onValue.listen((
          event,
        ) {
          sessionActive = event.snapshot.child('status').value == 'aktif';
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await Future.wait([
          if (participantsSubscription != null)
            participantsSubscription!.cancel(),
          if (attendanceSubscription != null) attendanceSubscription!.cancel(),
          if (sessionSubscription != null) sessionSubscription!.cancel(),
        ]);
      },
    );
    return controller.stream;
  }

  Future<SessionModel?> _getSession(String sessionId) async {
    final snapshot = await _db.ref('sessions/$sessionId').get();
    if (!snapshot.exists || snapshot.value is! Map) return null;
    return SessionModel.fromMap(
      sessionId,
      Map<dynamic, dynamic>.from(snapshot.value as Map),
    );
  }

  Future<void> _releaseClassClaim(
    DatabaseReference classRef,
    String sessionId,
  ) async {
    await classRef.runTransaction((current) {
      return current == sessionId
          ? Transaction.success(null)
          : Transaction.abort();
    });
  }

  Future<void> _releaseCodeClaim(
    DatabaseReference codeRef,
    String sessionId,
  ) async {
    await codeRef.runTransaction((current) {
      return current is Map && current['sessionId'] == sessionId
          ? Transaction.success(null)
          : Transaction.abort();
    });
  }

  List<SessionModel> _parseSessions(Object? value) {
    if (value is! Map) return <SessionModel>[];
    final sessions = value.entries.map((entry) {
      return SessionModel.fromMap(
        entry.key.toString(),
        Map<dynamic, dynamic>.from(entry.value as Map),
      );
    }).toList();
    sessions.sort((a, b) => b.waktuDibuat.compareTo(a.waktuDibuat));
    return sessions;
  }

  // ─────────────────────────────────────────
  // DOSEN — membuat sesi
  // ─────────────────────────────────────────

  Future<SessionModel> buatSesi({
    required String lecturerId,
    required String judulSesi,
    required String informasiPertemuan,
  }) async {
    final ref = _db.ref('sessions').push();
    final sessionId = ref.key!;
    final kode = CodeGenerator.generate();
    final now = DateTime.now().millisecondsSinceEpoch;

    final data = SessionModel(
      sessionId: sessionId,
      judulSesi: judulSesi,
      informasiPertemuan: informasiPertemuan,
      lecturerId: lecturerId,
      kodePresensi: kode,
      status: 'ditutup',
      waktuDibuat: now,
    );

    await ref.set(data.toMap());
    return data;
  }

  // ─────────────────────────────────────────
  // DOSEN — buka sesi
  // ─────────────────────────────────────────

  Future<void> bukaSesi(String sessionId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final session = await _db.ref('sessions/$sessionId').get();
    if (!session.exists || session.child('kodePresensi').value == null) {
      throw StateError(
        'Sesi tidak ditemukan atau kode presensi tidak tersedia',
      );
    }
    await _db.ref('sessions/$sessionId').update({
      'status': 'aktif',
      'kodePresensiAktif': session.child('kodePresensi').value,
      'waktuDibuka': now,
    });
  }

  // ─────────────────────────────────────────
  // DOSEN — tutup sesi
  // ─────────────────────────────────────────

  Future<void> tutupSesi(String sessionId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.ref('sessions/$sessionId').update({
      'status': 'ditutup',
      'kodePresensiAktif': null,
      'waktuDitutup': now,
    });
  }

  // ─────────────────────────────────────────
  // DOSEN — stream daftar sesi miliknya
  // ─────────────────────────────────────────

  Stream<List<SessionModel>> streamSesiDosen(String lecturerId) {
    return _db
        .ref('sessions')
        .orderByChild('lecturerId')
        .equalTo(lecturerId)
        .onValue
        .map((event) {
          if (!event.snapshot.exists || event.snapshot.value == null) return [];
          final map = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
          final list = map.entries
              .map(
                (e) => SessionModel.fromMap(
                  e.key as String,
                  Map<dynamic, dynamic>.from(e.value as Map),
                ),
              )
              .toList();
          list.sort((a, b) => b.waktuDibuat.compareTo(a.waktuDibuat));
          return list;
        });
  }

  // ─────────────────────────────────────────
  // DOSEN — stream detail satu sesi
  // ─────────────────────────────────────────

  Stream<SessionModel?> streamSesi(String sessionId) {
    return _db.ref('sessions/$sessionId').onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return null;
      return SessionModel.fromMap(
        sessionId,
        Map<dynamic, dynamic>.from(event.snapshot.value as Map),
      );
    });
  }

  // ─────────────────────────────────────────
  // DOSEN — daftar kehadiran untuk detail sesi
  // Mahasiswa belum presensi tampil sebagai Alpha (dihitung di tampilan)
  // ─────────────────────────────────────────

  Stream<List<AttendanceEntry>> streamKehadiranSesi(String sessionId) {
    late final StreamController<List<AttendanceEntry>> controller;
    StreamSubscription<Object?>? usersSubscription;
    StreamSubscription<Object?>? attendanceSubscription;
    Object? usersValue;
    Object? attendanceValue;
    var hasUsers = false;
    var hasAttendance = false;

    void emitRoster() {
      if (!hasUsers || !hasAttendance) return;
      final entries = <String, AttendanceEntry>{};
      if (usersValue != null) {
        final usersMap = Map<dynamic, dynamic>.from(usersValue as Map);
        for (final e in usersMap.entries) {
          final uid = e.key as String;
          final u = UserModel.fromMap(
            uid,
            Map<dynamic, dynamic>.from(e.value as Map),
          );
          entries[uid] = AttendanceEntry(
            studentId: uid,
            nama: u.nama,
            identitas: u.identitas,
            status: 'Alpha',
            hasCatatan: false,
          );
        }
      }
      if (attendanceValue != null) {
        final attMap = Map<dynamic, dynamic>.from(attendanceValue as Map);
        for (final e in attMap.entries) {
          final studentId = e.key as String;
          final att = AttendanceModel.fromMap(
            sessionId,
            studentId,
            Map<dynamic, dynamic>.from(e.value as Map),
          );
          final student = entries[studentId];
          if (student != null) {
            entries[studentId] = AttendanceEntry(
              studentId: studentId,
              nama: student.nama,
              identitas: student.identitas,
              status: att.status,
              hasCatatan: true,
            );
          }
        }
      }
      final list = entries.values.toList();
      list.sort((a, b) => a.nama.compareTo(b.nama));
      controller.add(list);
    }

    controller = StreamController<List<AttendanceEntry>>(
      onListen: () {
        usersSubscription = _watchRoster('users').listen((value) {
          usersValue = value;
          hasUsers = true;
          emitRoster();
        }, onError: controller.addError);
        attendanceSubscription = _watchRoster('attendance/$sessionId')
            .listen((value) {
              attendanceValue = value;
              hasAttendance = true;
              emitRoster();
            }, onError: controller.addError);
      },
      onPause: () {
        usersSubscription?.pause();
        attendanceSubscription?.pause();
      },
      onResume: () {
        usersSubscription?.resume();
        attendanceSubscription?.resume();
      },
      onCancel: () async {
        await Future.wait([
          if (usersSubscription != null) usersSubscription!.cancel(),
          if (attendanceSubscription != null) attendanceSubscription!.cancel(),
        ]);
      },
    );
    return controller.stream;
  }

  // ─────────────────────────────────────────
  // DOSEN — koreksi status kehadiran
  // Menulis attendance lalu memperbarui index mahasiswa yang bersangkutan
  // ─────────────────────────────────────────

  Future<void> koreksiStatus({
    required String sessionId,
    required String studentId,
    required String status, // Hadir | Izin | Sakit | Alpha
    required String dosenId,
  }) async {
    assert(['Hadir', 'Izin', 'Sakit', 'Alpha'].contains(status));
    final now = DateTime.now().millisecondsSinceEpoch;

    // Tulis attendance terlebih dahulu agar validasi rules index terpenuhi
    await _db.ref('attendance/$sessionId/$studentId').update({
      'status': status,
      'sessionId': sessionId,
      'studentId': studentId,
      'waktuPresensi': now,
    });

    // Perbarui persistent index riwayat mahasiswa yang dikoreksi
    // Rules: dosen pemilik sesi boleh menulis index studentId tertentu
    await _db.ref('users/$studentId/attendanceSessionIds/$sessionId').set(true);
  }

  // ─────────────────────────────────────────
  // MAHASISWA — cari sesi berdasarkan kode
  // ─────────────────────────────────────────

  Future<SessionModel?> cariSesiDenganKode(String kode) async {
    final snap = await _db
        .ref('sessions')
        .orderByChild('kodePresensiAktif')
        .equalTo(kode.trim().toUpperCase())
        .limitToFirst(1)
        .get();
    if (!snap.exists || snap.value == null) return null;
    final map = Map<dynamic, dynamic>.from(snap.value as Map);
    final entry = map.entries.first;
    final model = SessionModel.fromMap(
      entry.key as String,
      Map<dynamic, dynamic>.from(entry.value as Map),
    );
    return model;
  }

  // ─────────────────────────────────────────
  // MAHASISWA — presensi (atomik, cegah ganda)
  // ─────────────────────────────────────────

  /// Hasil: 'berhasil' | 'sudah_presensi' | 'sesi_tidak_aktif' | 'kode_tidak_valid'
  Future<String> presensi({
    required String kodeInput,
    required String studentId,
  }) async {
    final session = await cariSesiDenganKode(kodeInput);
    if (session == null) return 'kode_tidak_valid';
    if (!session.isAktif) return 'sesi_tidak_aktif';

    final ref = _db.ref('attendance/${session.sessionId}/$studentId');
    final now = DateTime.now().millisecondsSinceEpoch;

    // Transaksi atomik — cegah pengiriman ganda
    String hasil = 'berhasil';
    await ref.runTransaction((currentData) {
      if (currentData != null) {
        // Catatan sudah ada
        hasil = 'sudah_presensi';
        return Transaction.abort();
      }
      return Transaction.success({
        'sessionId': session.sessionId,
        'studentId': studentId,
        'status': 'Hadir',
        'waktuPresensi': now,
      });
    });

    if (hasil == 'berhasil') {
      // Simpan sessionId ke persistent index — tetap ada setelah restart
      // Rules: mahasiswa hanya bisa menulis index miliknya jika attendance sudah ada
      await _db
          .ref('users/$studentId/attendanceSessionIds/${session.sessionId}')
          .set(true);
    }

    return hasil;
  }

  // ─────────────────────────────────────────
  // MAHASISWA — riwayat kehadiran sendiri
  // Membaca dari persistent index di Firebase — tidak bergantung pada cache proses
  // ─────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getRiwayatMahasiswa(
    String studentId,
  ) async {
    final result = <Map<String, dynamic>>[];

    // Baca persistent index dari Firebase
    final indexValue = await _readValue(
      'users/$studentId/attendanceSessionIds',
    );
    if (indexValue == null) return result;

    final indexMap = Map<dynamic, dynamic>.from(indexValue as Map);
    final sessionIds = indexMap.keys.cast<String>().toList();

    for (final sessionId in sessionIds) {
      // Baca attendance record mahasiswa ini pada sesi tersebut
      final attValue = await _readValue('attendance/$sessionId/$studentId');
      if (attValue == null) continue;

      final att = AttendanceModel.fromMap(
        sessionId,
        studentId,
        Map<dynamic, dynamic>.from(attValue as Map),
      );

      // Status sesi dapat berubah setelah dibuka; baca data terbaru dari Firebase.
      final sessValue = await _readValue('sessions/$sessionId');
      final SessionModel? sess = sessValue == null
          ? null
          : SessionModel.fromMap(
              sessionId,
              Map<dynamic, dynamic>.from(sessValue as Map),
            );

      if (sess != null) {
        result.add({'session': sess, 'attendance': att});
      }
    }

    result.sort((a, b) {
      final aTime = (a['attendance'] as AttendanceModel).waktuPresensi;
      final bTime = (b['attendance'] as AttendanceModel).waktuPresensi;
      return bTime.compareTo(aTime);
    });
    return result;
  }
}
