import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/utils/validators.dart';

void main() {
  test('nama tidak boleh hanya spasi', () {
    expect(validateName('   '), 'Nama wajib diisi');
    expect(validateName('Budi'), isNull);
  });

  test('email harus diisi dan formatnya benar', () {
    expect(validateEmail(''), 'Email wajib diisi');
    expect(validateEmail('mahasiswa'), 'Format email tidak benar');
    expect(validateEmail('a@contoh.com'), isNull);
  });

  test('kata sandi minimal 6 karakter', () {
    expect(validatePassword('12345'), 'Kata sandi minimal 6 karakter');
    expect(validatePassword('123456'), isNull);
  });
}
