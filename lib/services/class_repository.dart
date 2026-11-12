import '../models/class_member_model.dart';
import '../models/class_model.dart';
import '../models/user_model.dart';

enum JoinClassResult {
  joined,
  reactivated,
  alreadyMember,
  invalidCode,
  classArchived,
}

abstract class ClassRepository {
  Stream<List<ClassModel>> watchLecturerClasses(String lecturerId);

  Stream<List<ClassModel>> watchStudentClasses(String studentId);

  Stream<List<ClassMemberModel>> watchMembers(String classId);

  Future<ClassModel> createClass({
    required String lecturerId,
    required String namaMataKuliah,
    required String labelKelas,
    required String semester,
    String deskripsi = '',
  });

  Future<JoinClassResult> joinClass({
    required UserModel student,
    required String code,
  });

  Future<void> setMemberActive({
    required String lecturerId,
    required String classId,
    required String studentId,
    required bool active,
  });
}
