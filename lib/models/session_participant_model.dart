class SessionParticipantModel {
  final String sessionId;
  final String studentId;
  final String nama;
  final String identitas;
  final int includedAt;

  const SessionParticipantModel({
    required this.sessionId,
    required this.studentId,
    required this.nama,
    required this.identitas,
    required this.includedAt,
  });

  factory SessionParticipantModel.fromMap(
    String sessionId,
    String studentId,
    Map<dynamic, dynamic> map,
  ) {
    return SessionParticipantModel(
      sessionId: sessionId,
      studentId: studentId,
      nama: (map['nama'] as String?) ?? '',
      identitas: (map['identitas'] as String?) ?? '',
      includedAt: (map['includedAt'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'nama': nama,
    'identitas': identitas,
    'includedAt': includedAt,
  };
}
