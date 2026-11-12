class ClassMemberModel {
  final String classId;
  final String studentId;
  final String nama;
  final String identitas;
  final int joinedAt;
  final String status;

  const ClassMemberModel({
    required this.classId,
    required this.studentId,
    required this.nama,
    required this.identitas,
    required this.joinedAt,
    required this.status,
  });

  bool get isActive => status == 'aktif';

  factory ClassMemberModel.fromMap(
    String classId,
    String studentId,
    Map<dynamic, dynamic> map,
  ) {
    return ClassMemberModel(
      classId: classId,
      studentId: studentId,
      nama: (map['nama'] as String?) ?? '',
      identitas: (map['identitas'] as String?) ?? '',
      joinedAt: (map['joinedAt'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? 'nonaktif',
    );
  }

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'identitas': identitas,
    'joinedAt': joinedAt,
    'status': status,
  };
}
