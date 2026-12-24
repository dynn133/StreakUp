import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/utils/validators.dart';

void main() {
  test('nama tidak boleh hanya spasi', () {
    expect(validateName('   '), 'Nama wajib diisi');
    expect(validateName('Budi'), isNull);
  });

  test('username 3 sampai 20 huruf, angka, titik, atau garis bawah', () {
    expect(validateUsername(' '), 'Username wajib diisi');
    for (final wrong in ['ab', 'u din', 'udin!', 'a' * 21]) {
      expect(validateUsername(wrong), isNotNull, reason: wrong);
    }
    expect(validateUsername('Udin_01.x'), isNull);
    expect(cleanUsername(' Udin '), 'udin');
  });

  test('umur 5 sampai 120 tahun', () {
    expect(validateAge(''), 'Umur wajib diisi');
    expect(validateAge('4'), isNotNull);
    expect(validateAge('121'), isNotNull);
    expect(validateAge('5'), isNull);
    expect(validateAge('120'), isNull);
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
