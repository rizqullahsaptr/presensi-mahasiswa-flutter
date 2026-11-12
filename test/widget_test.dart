import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  test('AppTheme palet status mengikuti desain navy yang disetujui', () {
    expect(StatusColors.hadir, equals(const Color(0xFF5E8FB5)));
    expect(StatusColors.izin, equals(const Color(0xFF244E73)));
    expect(StatusColors.sakit, equals(const Color(0xFFC07A2B)));
    expect(StatusColors.alpha, equals(const Color(0xFFB64B55)));

    expect(StatusColors.forStatus('Hadir'), equals(StatusColors.hadir));
    expect(StatusColors.forStatus('Izin'), equals(StatusColors.izin));
    expect(StatusColors.forStatus('Sakit'), equals(StatusColors.sakit));
    expect(StatusColors.forStatus('Alpha'), equals(StatusColors.alpha));
    // Default fallback untuk status tidak dikenal adalah alpha
    expect(StatusColors.forStatus('unknown'), equals(StatusColors.alpha));
  });
}
