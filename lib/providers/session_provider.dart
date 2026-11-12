import 'dart:async';

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../models/session_model.dart';
import '../models/attendance_model.dart';
import '../models/attendance_summary.dart';
import '../models/session_participant_model.dart';
import '../services/session_repository.dart';
import '../services/session_service.dart';

// ─────────────────────────────────────────
// Provider Mahasiswa
// ─────────────────────────────────────────

enum PresensiStatus {
  idle,
  loading,
  berhasil,
  sudahPresensi,
  sesiTidakAktif,
  kodeError,
  koneksiError,
}

class MahasiswaProvider extends ChangeNotifier {
  final SessionService _service;
  final UserModel user;

  /// Batas waktu pemuatan riwayat. Dapat diperpendek pada pengujian supaya
  /// keadaan "menggantung" tidak berputar tanpa akhir di perangkat nyata.
  final Duration riwayatTimeout;

  MahasiswaProvider(
    this._service,
    this.user, {
    this.riwayatTimeout = const Duration(seconds: 20),
  });

  PresensiStatus _presensiStatus = PresensiStatus.idle;
  List<Map<String, dynamic>> _riwayat = [];
  bool _loadingRiwayat = false;
  bool _riwayatError = false;
  SessionModel? _sesiDitemukan; // sesi yang ditemukan saat mahasiswa input kode

  PresensiStatus get presensiStatus => _presensiStatus;
  List<Map<String, dynamic>> get riwayat => List.unmodifiable(_riwayat);
  bool get loadingRiwayat => _loadingRiwayat;
  bool get riwayatError => _riwayatError;
  SessionModel? get sesiDitemukan => _sesiDitemukan;

  void resetPresensiStatus() {
    _presensiStatus = PresensiStatus.idle;
    _sesiDitemukan = null;
    notifyListeners();
  }

  Future<void> cariSesi(String kode) async {
    _presensiStatus = PresensiStatus.loading;
    _sesiDitemukan = null;
    notifyListeners();

    try {
      final sess = await _service.cariSesiDenganKode(kode);
      if (sess == null) {
        _presensiStatus = PresensiStatus.kodeError;
      } else if (!sess.isAktif) {
        _presensiStatus = PresensiStatus.sesiTidakAktif;
        _sesiDitemukan = sess;
      } else {
        _sesiDitemukan = sess;
        _presensiStatus = PresensiStatus.idle; // lanjut ke detail sesi
      }
    } catch (_) {
      _presensiStatus = PresensiStatus.koneksiError;
    }
    notifyListeners();
  }

  Future<void> presensi(String kode) async {
    _presensiStatus = PresensiStatus.loading;
    notifyListeners();

    try {
      final hasil = await _service.presensi(
        kodeInput: kode,
        studentId: user.uid,
      );
      switch (hasil) {
        case 'berhasil':
          _presensiStatus = PresensiStatus.berhasil;
          break;
        case 'sudah_presensi':
          _presensiStatus = PresensiStatus.sudahPresensi;
          break;
        case 'sesi_tidak_aktif':
          _presensiStatus = PresensiStatus.sesiTidakAktif;
          break;
        default:
          _presensiStatus = PresensiStatus.kodeError;
      }
    } catch (_) {
      _presensiStatus = PresensiStatus.koneksiError;
    }
    notifyListeners();
  }

  /// Memuat riwayat kehadiran mahasiswa.
  ///
  /// Keadaan dibedakan secara eksplisit: [loadingRiwayat] selama proses
  /// berjalan, [riwayatError] bila pembacaan gagal atau melewati batas waktu,
  /// dan daftar kosong hanya berarti server benar-benar mengembalikan nol
  /// catatan. Kegagalan tidak lagi disamarkan sebagai "belum ada riwayat",
  /// dan pemuatan tidak dapat berputar tanpa akhir karena ada batas waktu.
  Future<void> muatRiwayat() async {
    _loadingRiwayat = true;
    _riwayatError = false;
    notifyListeners();
    try {
      _riwayat = await _service
          .getRiwayatMahasiswa(user.uid)
          .timeout(riwayatTimeout);
      _riwayatError = false;
    } catch (_) {
      _riwayatError = true;
    }
    _loadingRiwayat = false;
    notifyListeners();
  }
}

// ─────────────────────────────────────────
// Provider Dosen
// ─────────────────────────────────────────

class DosenProvider extends ChangeNotifier {
  final SessionService _service;
  final UserModel user;

  DosenProvider(this._service, this.user);

  bool _loadingBuatSesi = false;
  bool _loadingAksi = false; // buka/tutup/koreksi
  String? _errorMessage;

  bool get loadingBuatSesi => _loadingBuatSesi;
  bool get loadingAksi => _loadingAksi;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Stream daftar sesi — langsung dari service
  Stream<List<SessionModel>> get streamSesi =>
      _service.streamSesiDosen(user.uid);

  // Stream detail satu sesi
  Stream<SessionModel?> streamDetailSesi(String sessionId) =>
      _service.streamSesi(sessionId);

  // Stream daftar kehadiran
  Stream<List<AttendanceEntry>> streamKehadiran(String sessionId) =>
      _service.streamKehadiranSesi(sessionId);

  Future<SessionModel?> buatSesi({
    required String judulSesi,
    required String informasiPertemuan,
  }) async {
    _loadingBuatSesi = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final sesi = await _service.buatSesi(
        lecturerId: user.uid,
        judulSesi: judulSesi,
        informasiPertemuan: informasiPertemuan,
      );
      _loadingBuatSesi = false;
      notifyListeners();
      return sesi;
    } catch (e) {
      _errorMessage = 'Gagal membuat sesi. Periksa koneksi.';
      _loadingBuatSesi = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> bukaSesi(String sessionId) async {
    _loadingAksi = true;
    notifyListeners();
    try {
      await _service.bukaSesi(sessionId);
      _loadingAksi = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal membuka sesi.';
      _loadingAksi = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> tutupSesi(String sessionId) async {
    _loadingAksi = true;
    notifyListeners();
    try {
      await _service.tutupSesi(sessionId);
      _loadingAksi = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Gagal menutup sesi.';
      _loadingAksi = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> koreksiStatus({
    required String sessionId,
    required String studentId,
    required String status,
  }) async {
    try {
      await _service.koreksiStatus(
        sessionId: sessionId,
        studentId: studentId,
        status: status,
        dosenId: user.uid,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Gagal mengoreksi status.';
      notifyListeners();
      return false;
    }
  }
}

enum SessionActionState {
  idle,
  loading,
  success,
  invalidInput,
  activeSessionConflict,
  noParticipants,
  legacyReadOnly,
  recoverableError,
}

enum AttendanceFlowState {
  idle,
  loading,
  success,
  alreadyPresent,
  sessionInactive,
  invalidCode,
  notParticipant,
  recoverableError,
}

class LecturerSessionProvider extends ChangeNotifier {
  LecturerSessionProvider(this._repository, this.user);

  final SessionRepository _repository;
  final UserModel user;

  SessionActionState _actionState = SessionActionState.idle;
  String? _errorMessage;

  SessionActionState get actionState => _actionState;
  String? get errorMessage => _errorMessage;

  Stream<List<SessionModel>> watchClassSessions(String classId) =>
      _repository.watchClassSessions(classId);

  Stream<List<SessionModel>> watchLegacySessions() =>
      _repository.watchLegacySessions(user.uid);

  Stream<List<SessionParticipantModel>> watchParticipants(String sessionId) =>
      _repository.watchParticipants(sessionId);

  Stream<List<AttendanceEntry>> watchSessionAttendance(String sessionId) =>
      _repository.watchSessionAttendance(sessionId);

  Future<AttendanceSummary> getClassSummary(String classId) =>
      _repository.getClassSummary(classId);

  Future<bool> correctAttendance({
    required String sessionId,
    required String studentId,
    required String status,
  }) async {
    try {
      await _repository.correctAttendance(
        lecturerId: user.uid,
        sessionId: sessionId,
        studentId: studentId,
        status: status,
      );
      return true;
    } catch (_) {
      _recoverableError('Koreksi kehadiran gagal. Coba lagi.');
      return false;
    }
  }

  Future<SessionModel?> createClassSession({
    required String classId,
    required int nomorPertemuan,
    required String judulSesi,
    String informasiPertemuan = '',
  }) async {
    if (classId.trim().isEmpty ||
        nomorPertemuan <= 0 ||
        judulSesi.trim().isEmpty) {
      _actionState = SessionActionState.invalidInput;
      _errorMessage = 'Kelas, nomor pertemuan, dan judul wajib valid.';
      notifyListeners();
      return null;
    }
    _setLoading();
    try {
      final session = await _repository.createClassSession(
        lecturerId: user.uid,
        classId: classId,
        nomorPertemuan: nomorPertemuan,
        judulSesi: judulSesi,
        informasiPertemuan: informasiPertemuan,
      );
      _actionState = SessionActionState.success;
      notifyListeners();
      return session;
    } catch (_) {
      _recoverableError('Gagal membuat pertemuan. Coba lagi.');
      return null;
    }
  }

  Future<OpenSessionResult?> openClassSession(String sessionId) async {
    _setLoading();
    try {
      final result = await _repository.openClassSession(
        lecturerId: user.uid,
        sessionId: sessionId,
      );
      _actionState = switch (result) {
        OpenSessionResult.opened ||
        OpenSessionResult.reopened => SessionActionState.success,
        OpenSessionResult.classAlreadyHasActiveSession =>
          SessionActionState.activeSessionConflict,
        OpenSessionResult.noParticipants => SessionActionState.noParticipants,
      };
      notifyListeners();
      return result;
    } on UnsupportedError {
      _actionState = SessionActionState.legacyReadOnly;
      _errorMessage = 'Sesi lama hanya dapat dilihat.';
      notifyListeners();
      return null;
    } catch (_) {
      _recoverableError('Gagal membuka sesi. Coba lagi.');
      return null;
    }
  }

  Future<bool> closeClassSession(String sessionId) async {
    _setLoading();
    try {
      await _repository.closeClassSession(
        lecturerId: user.uid,
        sessionId: sessionId,
      );
      _actionState = SessionActionState.success;
      notifyListeners();
      return true;
    } on UnsupportedError {
      _actionState = SessionActionState.legacyReadOnly;
      _errorMessage = 'Sesi lama hanya dapat dilihat.';
      notifyListeners();
      return false;
    } catch (_) {
      _recoverableError('Gagal menutup sesi. Coba lagi.');
      return false;
    }
  }

  void _setLoading() {
    _actionState = SessionActionState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _recoverableError(String message) {
    _actionState = SessionActionState.recoverableError;
    _errorMessage = message;
    notifyListeners();
  }
}

class StudentSessionProvider extends ChangeNotifier {
  StudentSessionProvider(
    this._repository,
    this.user, {
    this.operationTimeout = const Duration(seconds: 20),
  });

  final SessionRepository _repository;
  final UserModel user;
  final Duration operationTimeout;

  AttendanceFlowState _attendanceState = AttendanceFlowState.idle;
  String? _errorMessage;
  List<Map<String, dynamic>> _history = const [];
  bool _historyLoading = false;
  bool _historyError = false;

  AttendanceFlowState get attendanceState => _attendanceState;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get history => List.unmodifiable(_history);
  bool get historyLoading => _historyLoading;
  bool get historyError => _historyError;

  Future<AttendanceWriteResult?> submitAttendance(String code) async {
    _attendanceState = AttendanceFlowState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final result = await _repository
          .submitAttendance(code: code, studentId: user.uid)
          .timeout(operationTimeout);
      _attendanceState = switch (result) {
        AttendanceWriteResult.success => AttendanceFlowState.success,
        AttendanceWriteResult.alreadyPresent =>
          AttendanceFlowState.alreadyPresent,
        AttendanceWriteResult.sessionInactive =>
          AttendanceFlowState.sessionInactive,
        AttendanceWriteResult.invalidCode => AttendanceFlowState.invalidCode,
        AttendanceWriteResult.notParticipant =>
          AttendanceFlowState.notParticipant,
      };
      notifyListeners();
      return result;
    } catch (_) {
      _attendanceState = AttendanceFlowState.recoverableError;
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      notifyListeners();
      return null;
    }
  }

  void resetAttendanceState() {
    _attendanceState = AttendanceFlowState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _historyLoading = true;
    _historyError = false;
    notifyListeners();
    try {
      _history = await _repository
          .getStudentHistory(user.uid)
          .timeout(operationTimeout);
    } catch (_) {
      _historyError = true;
    }
    _historyLoading = false;
    notifyListeners();
  }
}
