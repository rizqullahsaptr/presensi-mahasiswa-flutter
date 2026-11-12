class ClassModel {
  final String classId;
  final String lecturerId;
  final String namaMataKuliah;
  final String labelKelas;
  final String semester;
  final String deskripsi;
  final String joinCode;
  final String status;
  final int createdAt;
  final int updatedAt;
  final String? activeSessionId;

  const ClassModel({
    required this.classId,
    required this.lecturerId,
    required this.namaMataKuliah,
    required this.labelKelas,
    required this.semester,
    required this.deskripsi,
    required this.joinCode,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.activeSessionId,
  });

  bool get isActive => status == 'aktif';

  factory ClassModel.fromMap(String classId, Map<dynamic, dynamic> map) {
    return ClassModel(
      classId: classId,
      lecturerId: (map['lecturerId'] as String?) ?? '',
      namaMataKuliah: (map['namaMataKuliah'] as String?) ?? '',
      labelKelas: (map['labelKelas'] as String?) ?? '',
      semester: (map['semester'] as String?) ?? '',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      joinCode: (map['joinCode'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'diarsipkan',
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
      activeSessionId: map['activeSessionId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'lecturerId': lecturerId,
    'namaMataKuliah': namaMataKuliah,
    'labelKelas': labelKelas,
    'semester': semester,
    'deskripsi': deskripsi,
    'joinCode': joinCode,
    'status': status,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    if (activeSessionId != null) 'activeSessionId': activeSessionId,
  };
}
