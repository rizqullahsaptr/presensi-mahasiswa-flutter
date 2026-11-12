// Model sesi presensi — node sessions/{sessionId}
class SessionModel {
  final String sessionId;
  final String? classId;
  final int? nomorPertemuan;
  final String judulSesi;
  final String informasiPertemuan;
  final String lecturerId;
  final String kodePresensi;
  final String status; // 'aktif' | 'ditutup'
  final int waktuDibuat;
  final int? waktuDibuka;
  final int? waktuDitutup;

  const SessionModel({
    required this.sessionId,
    this.classId,
    this.nomorPertemuan,
    required this.judulSesi,
    required this.informasiPertemuan,
    required this.lecturerId,
    required this.kodePresensi,
    required this.status,
    required this.waktuDibuat,
    this.waktuDibuka,
    this.waktuDitutup,
  });

  bool get isAktif => status == 'aktif';
  bool get isLegacy => classId == null || classId!.isEmpty;

  factory SessionModel.fromMap(String sessionId, Map<dynamic, dynamic> map) {
    return SessionModel(
      sessionId: sessionId,
      classId: map['classId'] as String?,
      nomorPertemuan: (map['nomorPertemuan'] as num?)?.toInt(),
      judulSesi: (map['judulSesi'] as String?) ?? '',
      informasiPertemuan: (map['informasiPertemuan'] as String?) ?? '',
      lecturerId: (map['lecturerId'] as String?) ?? '',
      kodePresensi: (map['kodePresensi'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'ditutup',
      waktuDibuat: (map['waktuDibuat'] as int?) ?? 0,
      waktuDibuka: map['waktuDibuka'] as int?,
      waktuDitutup: map['waktuDitutup'] as int?,
    );
  }

  Map<String, dynamic> toMap() => {
    if (classId != null) 'classId': classId,
    if (nomorPertemuan != null) 'nomorPertemuan': nomorPertemuan,
    'judulSesi': judulSesi,
    'informasiPertemuan': informasiPertemuan,
    'lecturerId': lecturerId,
    'kodePresensi': kodePresensi,
    'status': status,
    'waktuDibuat': waktuDibuat,
    if (waktuDibuka != null) 'waktuDibuka': waktuDibuka,
    if (waktuDitutup != null) 'waktuDitutup': waktuDitutup,
  };

  SessionModel copyWith({
    String? sessionId,
    String? classId,
    int? nomorPertemuan,
    String? judulSesi,
    String? informasiPertemuan,
    String? lecturerId,
    String? kodePresensi,
    String? status,
    int? waktuDibuat,
    int? waktuDibuka,
    int? waktuDitutup,
  }) {
    return SessionModel(
      sessionId: sessionId ?? this.sessionId,
      classId: classId ?? this.classId,
      nomorPertemuan: nomorPertemuan ?? this.nomorPertemuan,
      judulSesi: judulSesi ?? this.judulSesi,
      informasiPertemuan: informasiPertemuan ?? this.informasiPertemuan,
      lecturerId: lecturerId ?? this.lecturerId,
      kodePresensi: kodePresensi ?? this.kodePresensi,
      status: status ?? this.status,
      waktuDibuat: waktuDibuat ?? this.waktuDibuat,
      waktuDibuka: waktuDibuka ?? this.waktuDibuka,
      waktuDitutup: waktuDitutup ?? this.waktuDitutup,
    );
  }
}
