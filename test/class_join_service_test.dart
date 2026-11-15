import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/services/class_repository.dart';
import 'package:presensi_mahasiswa/services/class_service.dart';

const student = UserModel(
  uid: 'mhs1',
  nama: 'Mahasiswa Satu',
  email: 'fixture@example.test',
  identitas: 'M001',
  role: 'mahasiswa',
);

void main() {
  test(
    'first join does not read protected class before membership is granted',
    () async {
      final db = _JoinDatabase();
      final service = ClassService(database: db, now: () => 1200);
      expect(
        await service.joinClass(student: student, code: 'abc123'),
        JoinClassResult.joined,
      );
      expect(db.member?['status'], 'aktif');
      expect(db.index, isTrue);
      expect(db.reads, ['classJoinCodes/ABC123', 'classMembers/kelas1/mhs1']);
    },
  );

  test(
    'reactivation preserves join timestamp without reading a protected class',
    () async {
      final db = _JoinDatabase()
        ..member = {'status': 'nonaktif', 'joinedAt': 1000};
      expect(
        await ClassService(database: db)
            .joinClass(student: student, code: 'ABC123'),
        JoinClassResult.reactivated,
      );
      expect(db.member?['joinedAt'], 1000);
    },
  );

  test('duplicate join reads an accessible class and makes no write', () async {
    final db = _JoinDatabase()..member = {'status': 'aktif', 'joinedAt': 1000};
    expect(
      await ClassService(database: db)
          .joinClass(student: student, code: 'ABC123'),
      JoinClassResult.alreadyMember,
    );
    expect(db.writes, 0);
  });

  test('server rejection does not create membership or index', () async {
    final db = _JoinDatabase()..rejectWrite = true;
    await expectLater(
      ClassService(database: db).joinClass(student: student, code: 'ABC123'),
      throwsA(isA<FirebaseException>()),
    );
    expect(db.member, isNull);
    expect(db.index, isFalse);
  });
}

class _JoinDatabase extends Fake implements FirebaseDatabase {
  final reads = <String>[];
  Map<String, Object?>? member;
  bool index = false;
  bool rejectWrite = false;
  int writes = 0;
  @override
  DatabaseReference ref([String? path]) => _JoinReference(this, path ?? '');
}

class _JoinReference extends Fake implements DatabaseReference {
  _JoinReference(this.db, this.path);
  final _JoinDatabase db;
  @override
  final String path;
  @override
  Future<DataSnapshot> get() async {
    db.reads.add(path);
    if (path == 'classJoinCodes/ABC123') {
      return _Snapshot({'classId': 'kelas1', 'lecturerId': 'dosen1'});
    }
    if (path == 'classMembers/kelas1/mhs1') return _Snapshot(db.member);
    if (path == 'classes/kelas1') {
      if (db.member?['status'] != 'aktif') {
        throw FirebaseException(
          plugin: 'firebase_database',
          code: 'permission-denied',
        );
      }
      return _Snapshot({'status': 'aktif'});
    }
    return _Snapshot(null);
  }

  @override
  Future<void> update(Map<String, Object?> value) async {
    if (db.rejectWrite) {
      throw FirebaseException(
        plugin: 'firebase_database',
        code: 'permission-denied',
      );
    }
    db.writes++;
    db.member = Map<String, Object?>.from(
      value['classMembers/kelas1/mhs1'] as Map,
    );
    db.index = value['users/mhs1/classIds/kelas1'] == true;
  }
}

class _Snapshot extends Fake implements DataSnapshot {
  _Snapshot(this.value);
  @override
  final Object? value;
  @override
  bool get exists => value != null;
}
