import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/class_model.dart';
import '../models/class_member_model.dart';
import '../models/user_model.dart';
import '../services/class_repository.dart';
import '../utils/code_generator.dart';

enum ClassStreamState { loading, data, error }

enum ClassOperationState { idle, loading, success, error }

enum StudentJoinState {
  idle,
  loading,
  joined,
  reactivated,
  alreadyMember,
  invalidCode,
  classArchived,
  error,
}

class LecturerClassProvider extends ChangeNotifier {
  LecturerClassProvider(this._repository, this.user) {
    _subscription = _repository
        .watchLecturerClasses(user.uid)
        .listen(_onClasses, onError: _onStreamError);
  }

  final ClassRepository _repository;
  final UserModel user;
  late final StreamSubscription<List<ClassModel>> _subscription;

  List<ClassModel> _classes = const [];
  ClassStreamState _streamState = ClassStreamState.loading;
  ClassOperationState _operationState = ClassOperationState.idle;
  String? _errorMessage;

  List<ClassModel> get classes => List.unmodifiable(_classes);
  ClassStreamState get streamState => _streamState;
  ClassOperationState get operationState => _operationState;
  String? get errorMessage => _errorMessage;

  Stream<List<ClassMemberModel>> watchMembers(String classId) =>
      _repository.watchMembers(classId);

  Future<bool> setMemberActive({
    required String classId,
    required String studentId,
    required bool active,
  }) async {
    try {
      await _repository.setMemberActive(
        lecturerId: user.uid,
        classId: classId,
        studentId: studentId,
        active: active,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Status peserta gagal diperbarui.';
      notifyListeners();
      return false;
    }
  }

  Future<ClassModel?> createClass({
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  }) async {
    _operationState = ClassOperationState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository.createClass(
        lecturerId: user.uid,
        namaMataKuliah: namaMataKuliah,
        labelKelas: labelKelas,
        semester: semester,
        deskripsi: deskripsi,
      );
      _operationState = ClassOperationState.success;
      notifyListeners();
      return result;
    } catch (_) {
      _operationState = ClassOperationState.error;
      _errorMessage = 'Gagal membuat kelas. Periksa koneksi lalu coba lagi.';
      notifyListeners();
      return null;
    }
  }

  void clearOperation() {
    _operationState = ClassOperationState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void _onClasses(List<ClassModel> value) {
    _classes = _deduplicate(value);
    _streamState = ClassStreamState.data;
    _errorMessage = null;
    notifyListeners();
  }

  void _onStreamError(Object _) {
    _streamState = ClassStreamState.error;
    _errorMessage = 'Daftar kelas gagal dimuat. Coba lagi.';
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class StudentClassProvider extends ChangeNotifier {
  StudentClassProvider(this._repository, this.user) {
    _subscription = _repository
        .watchStudentClasses(user.uid)
        .listen(_onClasses, onError: _onStreamError);
  }

  final ClassRepository _repository;
  final UserModel user;
  late final StreamSubscription<List<ClassModel>> _subscription;

  List<ClassModel> _classes = const [];
  ClassStreamState _streamState = ClassStreamState.loading;
  StudentJoinState _joinState = StudentJoinState.idle;
  String? _errorMessage;

  List<ClassModel> get classes => List.unmodifiable(_classes);
  ClassStreamState get streamState => _streamState;
  StudentJoinState get joinState => _joinState;
  String? get errorMessage => _errorMessage;

  Future<JoinClassResult?> joinClass(String code) async {
    _joinState = StudentJoinState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository.joinClass(
        student: user,
        code: CodeGenerator.normalize(code),
      );
      _joinState = switch (result) {
        JoinClassResult.joined => StudentJoinState.joined,
        JoinClassResult.reactivated => StudentJoinState.reactivated,
        JoinClassResult.alreadyMember => StudentJoinState.alreadyMember,
        JoinClassResult.invalidCode => StudentJoinState.invalidCode,
        JoinClassResult.classArchived => StudentJoinState.classArchived,
      };
      notifyListeners();
      return result;
    } on FirebaseException catch (error) {
      _joinState = StudentJoinState.error;
      _errorMessage =
          error.code == 'permission-denied' || error.code == 'permission_denied'
          ? 'Tidak diizinkan bergabung. Hubungi dosen untuk memeriksa kelas.'
          : 'Gagal bergabung ke kelas. Periksa koneksi lalu coba lagi.';
      notifyListeners();
      return null;
    } catch (_) {
      _joinState = StudentJoinState.error;
      _errorMessage =
          'Gagal bergabung ke kelas. Periksa koneksi lalu coba lagi.';
      notifyListeners();
      return null;
    }
  }

  void clearJoinState() {
    _joinState = StudentJoinState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void _onClasses(List<ClassModel> value) {
    _classes = _deduplicate(value);
    _streamState = ClassStreamState.data;
    _errorMessage = null;
    notifyListeners();
  }

  void _onStreamError(Object _) {
    _streamState = ClassStreamState.error;
    _errorMessage = 'Daftar kelas gagal dimuat. Coba lagi.';
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

List<ClassModel> _deduplicate(List<ClassModel> value) {
  final byId = <String, ClassModel>{};
  for (final item in value) {
    byId[item.classId] = item;
  }
  return List.unmodifiable(byId.values);
}
