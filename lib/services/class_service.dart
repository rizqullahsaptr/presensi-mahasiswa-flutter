import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../models/class_member_model.dart';
import '../models/class_model.dart';
import '../models/user_model.dart';
import '../utils/code_generator.dart';
import 'class_repository.dart';

class ClassService implements ClassRepository {
  ClassService({
    FirebaseDatabase? database,
    String Function()? generateCode,
    int Function()? now,
    this.maxCodeAttempts = 8,
  }) : _db = database ?? FirebaseDatabase.instance,
       _generateCode = generateCode ?? CodeGenerator.generate,
       _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final FirebaseDatabase _db;
  final String Function() _generateCode;
  final int Function() _now;
  final int maxCodeAttempts;

  @override
  Stream<List<ClassModel>> watchLecturerClasses(String lecturerId) {
    return _db
        .ref('classes')
        .orderByChild('lecturerId')
        .equalTo(lecturerId)
        .onValue
        .map((event) => _parseClasses(event.snapshot.value));
  }

  @override
  Stream<List<ClassModel>> watchStudentClasses(String studentId) {
    return _db.ref('users/$studentId/classIds').onValue.asyncMap((event) async {
      final value = event.snapshot.value;
      if (value is! Map) return <ClassModel>[];

      final classes = await Future.wait(
        value.keys.map((id) async {
          final classId = id.toString();
          final snapshot = await _db.ref('classes/$classId').get();
          if (!snapshot.exists || snapshot.value is! Map) return null;
          return ClassModel.fromMap(
            classId,
            Map<dynamic, dynamic>.from(snapshot.value as Map),
          );
        }),
      );
      return _sortClasses(classes.whereType<ClassModel>().toList());
    });
  }

  @override
  Stream<List<ClassMemberModel>> watchMembers(String classId) {
    return _db.ref('classMembers/$classId').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <ClassMemberModel>[];
      final members = value.entries.map((entry) {
        return ClassMemberModel.fromMap(
          classId,
          entry.key.toString(),
          Map<dynamic, dynamic>.from(entry.value as Map),
        );
      }).toList();
      members.sort((a, b) => a.nama.compareTo(b.nama));
      return members;
    });
  }

  @override
  Future<ClassModel> createClass({
    required String lecturerId,
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  }) async {
    final classRef = _db.ref('classes').push();
    final classId = classRef.key!;

    for (var attempt = 0; attempt < maxCodeAttempts; attempt++) {
      final code = CodeGenerator.normalize(_generateCode());
      if (!CodeGenerator.isValid(code)) continue;
      final codeRef = _db.ref('classJoinCodes/$code');
      final claim = await codeRef.runTransaction((current) {
        if (current != null) return Transaction.abort();
        return Transaction.success({
          'classId': classId,
          'lecturerId': lecturerId,
        });
      });
      if (!claim.committed) continue;

      final timestamp = _now();
      final model = ClassModel(
        classId: classId,
        lecturerId: lecturerId,
        namaMataKuliah: namaMataKuliah.trim(),
        labelKelas: labelKelas.trim(),
        semester: semester.trim(),
        deskripsi: deskripsi.trim(),
        joinCode: code,
        status: 'aktif',
        createdAt: timestamp,
        updatedAt: timestamp,
      );

      try {
        await classRef.set(model.toMap());
        return model;
      } catch (_) {
        await _releaseCodeClaim(codeRef, classId);
        rethrow;
      }
    }
    throw StateError('Tidak dapat membuat kode kelas yang unik.');
  }

  @override
  Future<JoinClassResult> joinClass({
    required UserModel student,
    required String code,
  }) async {
    final normalized = CodeGenerator.normalize(code);
    if (!CodeGenerator.isValid(normalized)) {
      return JoinClassResult.invalidCode;
    }

    final codeSnapshot = await _db.ref('classJoinCodes/$normalized').get();
    if (!codeSnapshot.exists || codeSnapshot.value is! Map) {
      return JoinClassResult.invalidCode;
    }
    final codeData = Map<dynamic, dynamic>.from(codeSnapshot.value as Map);
    final classId = codeData['classId'] as String?;
    if (classId == null || classId.isEmpty) {
      return JoinClassResult.invalidCode;
    }

    final memberRef = _db.ref('classMembers/$classId/${student.uid}');
    final memberSnapshot = await memberRef.get();
    final existing = memberSnapshot.exists && memberSnapshot.value is Map
        ? Map<dynamic, dynamic>.from(memberSnapshot.value as Map)
        : null;
    if (existing?['status'] == 'aktif') {
      final classSnapshot = await _db.ref('classes/$classId').get();
      if (!classSnapshot.exists || classSnapshot.value is! Map) {
        return JoinClassResult.invalidCode;
      }
      if ((classSnapshot.value as Map)['status'] != 'aktif') {
        return JoinClassResult.classArchived;
      }
      return JoinClassResult.alreadyMember;
    }

    final joinedAt = (existing?['joinedAt'] as num?)?.toInt() ?? _now();
    // Non-members cannot read classes yet. Rules validate the code and active
    // class while granting membership; the class stream reads it afterwards.
    await _db.ref().update({
      'classMembers/$classId/${student.uid}': {
        'nama': student.nama,
        'identitas': student.identitas,
        'joinedAt': joinedAt,
        'status': 'aktif',
        'joinCode': normalized,
      },
      'users/${student.uid}/classIds/$classId': true,
    });

    return existing == null
        ? JoinClassResult.joined
        : JoinClassResult.reactivated;
  }

  @override
  Future<void> setMemberActive({
    required String lecturerId,
    required String classId,
    required String studentId,
    required bool active,
  }) {
    return _db
        .ref('classMembers/$classId/$studentId/status')
        .set(active ? 'aktif' : 'nonaktif');
  }

  Future<void> _releaseCodeClaim(
    DatabaseReference codeRef,
    String classId,
  ) async {
    await codeRef.runTransaction((current) {
      if (current is Map && current['classId'] == classId) {
        return Transaction.success(null);
      }
      return Transaction.abort();
    });
  }

  List<ClassModel> _parseClasses(Object? value) {
    if (value is! Map) return <ClassModel>[];
    final result = value.entries.map((entry) {
      return ClassModel.fromMap(
        entry.key.toString(),
        Map<dynamic, dynamic>.from(entry.value as Map),
      );
    }).toList();
    return _sortClasses(result);
  }

  List<ClassModel> _sortClasses(List<ClassModel> classes) {
    classes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return classes;
  }
}
