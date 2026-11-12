// Model catatan kehadiran — node attendance/{sessionId}/{studentId}
// Status valid: Hadir, Izin, Sakit, Alpha
class AttendanceModel {
  final String sessionId;
  final String studentId;
  final String status; // 'Hadir' | 'Izin' | 'Sakit' | 'Alpha'
  final int waktuPresensi;
  final String? updatedBy;
  final int? updatedAt;

  const AttendanceModel({
    required this.sessionId,
    required this.studentId,
    required this.status,
    required this.waktuPresensi,
    this.updatedBy,
    this.updatedAt,
  });

  factory AttendanceModel.fromMap(
    String sessionId,
    String studentId,
    Map<dynamic, dynamic> map,
  ) {
    return AttendanceModel(
      sessionId: sessionId,
      studentId: studentId,
      status: (map['status'] as String?) ?? 'Alpha',
      waktuPresensi: (map['waktuPresensi'] as int?) ?? 0,
      updatedBy: map['updatedBy'] as String?,
      updatedAt: (map['updatedAt'] as num?)?.toInt(),
    );
  }

  bool get isHadir => status == 'Hadir';
  bool get isIzin => status == 'Izin';
  bool get isSakit => status == 'Sakit';
  bool get isAlpha => status == 'Alpha';

  Map<String, dynamic> toMap() => {
    'sessionId': sessionId,
    'studentId': studentId,
    'status': status,
    'waktuPresensi': waktuPresensi,
    if (updatedBy != null) 'updatedBy': updatedBy,
    if (updatedAt != null) 'updatedAt': updatedAt,
  };
}

String resolveDisplayStatus({
  required bool sessionActive,
  required AttendanceModel? attendance,
}) {
  if (attendance != null) return attendance.status;
  return sessionActive ? 'Belum presensi' : 'Alpha';
}

// Kelas bantuan untuk menampilkan data kehadiran mahasiswa di Detail Sesi Dosen
// Mahasiswa yang belum memiliki catatan ditampilkan dengan status Alpha (default)
class AttendanceEntry {
  final String studentId;
  final String nama;
  final String identitas; // NIM
  final String status; // default 'Alpha' jika belum ada catatan
  final bool
  hasCatatan; // false = belum presensi, status dihitung dari tampilan

  const AttendanceEntry({
    required this.studentId,
    required this.nama,
    required this.identitas,
    required this.status,
    required this.hasCatatan,
  });
}
