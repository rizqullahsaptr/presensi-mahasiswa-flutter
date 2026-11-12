class AttendanceSummary {
  final int hadir;
  final int izin;
  final int sakit;
  final int alpha;

  const AttendanceSummary({
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
  });

  int get total => hadir + izin + sakit + alpha;

  double get attendanceRate => total == 0 ? 0 : hadir * 100 / total;

  factory AttendanceSummary.fromStatuses(Iterable<String> statuses) {
    var hadir = 0;
    var izin = 0;
    var sakit = 0;
    var alpha = 0;
    for (final status in statuses) {
      switch (status) {
        case 'Hadir':
          hadir++;
          break;
        case 'Izin':
          izin++;
          break;
        case 'Sakit':
          sakit++;
          break;
        case 'Alpha':
          alpha++;
          break;
      }
    }
    return AttendanceSummary(
      hadir: hadir,
      izin: izin,
      sakit: sakit,
      alpha: alpha,
    );
  }
}
