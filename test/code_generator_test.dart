import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_mahasiswa/utils/code_generator.dart';

void main() {
  test('generated codes are six uppercase alphanumeric characters', () {
    final pattern = RegExp(r'^[A-Z0-9]{6}$');

    for (var i = 0; i < 200; i++) {
      expect(CodeGenerator.generate(), matches(pattern));
    }
  });
}
