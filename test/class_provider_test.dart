import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/models/class_member_model.dart';
import 'package:presensi_mahasiswa/models/class_model.dart';
import 'package:presensi_mahasiswa/models/user_model.dart';
import 'package:presensi_mahasiswa/providers/class_provider.dart';
import 'package:presensi_mahasiswa/services/class_repository.dart';

const lecturer = UserModel(
  uid: 'dosen1',
  nama: 'Dosen Satu',
  email: 'dosen@test.com',
  identitas: 'D001',
  role: 'dosen',
);

const student = UserModel(
  uid: 'mhs1',
  nama: 'Mahasiswa Satu',
  email: 'mhs@test.com',
  identitas: 'M001',
  role: 'mahasiswa',
);

ClassModel kelas({String id = 'kelas1', String status = 'aktif'}) => ClassModel(
  classId: id,
  lecturerId: lecturer.uid,
  namaMataKuliah: 'Mobile Programming',
  labelKelas: 'H',
  semester: 'Ganjil 2026/2027',
  deskripsi: '',
  joinCode: 'ABC123',
  status: status,
  createdAt: 1,
  updatedAt: 1,
);

void main() {
  test('create class exposes loading success and error states', () async {
    final repo = FakeClassRepository()
      ..createCompleter = Completer<ClassModel>();
    final provider = LecturerClassProvider(repo, lecturer);

    final pending = provider.createClass(
      namaMataKuliah: 'Mobile Programming',
      labelKelas: 'H',
      semester: 'Ganjil 2026/2027',
    );
    expect(provider.operationState, ClassOperationState.loading);

    final created = kelas();
    repo.createCompleter!.complete(created);
    expect(await pending, same(created));
    expect(provider.operationState, ClassOperationState.success);
    expect(provider.errorMessage, isNull);

    repo.createError = StateError('offline');
    expect(
      await provider.createClass(
        namaMataKuliah: 'Basis Data',
        labelKelas: 'A',
        semester: 'Ganjil 2026/2027',
      ),
      isNull,
    );
    expect(provider.operationState, ClassOperationState.error);
    expect(provider.errorMessage, isNotEmpty);

    provider.dispose();
    await repo.close();
  });

  test('join maps all JoinClassResult values to distinct UI states', () async {
    final repo = FakeClassRepository();
    final provider = StudentClassProvider(repo, student);
    final states = <JoinClassResult, StudentJoinState>{};

    for (final result in JoinClassResult.values) {
      repo.nextJoinResult = result;
      expect(await provider.joinClass('abc123'), result);
      states[result] = provider.joinState;
    }

    expect(states.values.toSet(), hasLength(JoinClassResult.values.length));
    expect(repo.lastJoinCode, 'ABC123');
    provider.dispose();
    await repo.close();
  });

  test('joining twice does not append a duplicate class', () async {
    final repo = FakeClassRepository();
    final provider = StudentClassProvider(repo, student);
    repo.emitStudentClasses([kelas()]);
    await pumpEventQueue();

    repo.nextJoinResult = JoinClassResult.alreadyMember;
    await provider.joinClass('ABC123');
    repo.emitStudentClasses([kelas(), kelas()]);
    await pumpEventQueue();

    expect(provider.classes.map((item) => item.classId), ['kelas1']);
    provider.dispose();
    await repo.close();
  });

  test('reactivation replaces inactive membership state', () async {
    final repo = FakeClassRepository();
    final provider = StudentClassProvider(repo, student);
    repo.emitStudentClasses([kelas(status: 'diarsipkan')]);
    await pumpEventQueue();

    repo.nextJoinResult = JoinClassResult.reactivated;
    await provider.joinClass('ABC123');
    repo.emitStudentClasses([kelas(status: 'aktif')]);
    await pumpEventQueue();

    expect(provider.joinState, StudentJoinState.reactivated);
    expect(provider.classes.single.status, 'aktif');
    provider.dispose();
    await repo.close();
  });

  test('stream error is not displayed as an empty class list', () async {
    final repo = FakeClassRepository();
    final provider = LecturerClassProvider(repo, lecturer);
    repo.emitLecturerClasses([kelas()]);
    await pumpEventQueue();
    repo.lecturerController.addError(StateError('stream putus'));
    await pumpEventQueue();

    expect(provider.classes, hasLength(1));
    expect(provider.streamState, ClassStreamState.error);
    expect(provider.errorMessage, isNotEmpty);
    provider.dispose();
    await repo.close();
  });
}

class FakeClassRepository implements ClassRepository {
  final lecturerController = StreamController<List<ClassModel>>.broadcast();
  final studentController = StreamController<List<ClassModel>>.broadcast();
  final memberController = StreamController<List<ClassMemberModel>>.broadcast();

  Completer<ClassModel>? createCompleter;
  Object? createError;
  JoinClassResult nextJoinResult = JoinClassResult.joined;
  String? lastJoinCode;

  void emitLecturerClasses(List<ClassModel> value) =>
      lecturerController.add(value);

  void emitStudentClasses(List<ClassModel> value) =>
      studentController.add(value);

  Future<void> close() async {
    await lecturerController.close();
    await studentController.close();
    await memberController.close();
  }

  @override
  Stream<List<ClassModel>> watchLecturerClasses(String lecturerId) =>
      lecturerController.stream;

  @override
  Stream<List<ClassModel>> watchStudentClasses(String studentId) =>
      studentController.stream;

  @override
  Stream<List<ClassMemberModel>> watchMembers(String classId) =>
      memberController.stream;

  @override
  Future<ClassModel> createClass({
    required String lecturerId,
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  }) async {
    if (createError case final error?) throw error;
    return createCompleter?.future ?? kelas();
  }

  @override
  Future<JoinClassResult> joinClass({
    required UserModel student,
    required String code,
  }) async {
    lastJoinCode = code;
    return nextJoinResult;
  }

  @override
  Future<void> setMemberActive({
    required String lecturerId,
    required String classId,
    required String studentId,
    required bool active,
  }) async {}
}
