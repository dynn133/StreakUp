/// Pemeriksa isian form. Hasil null berarti isian sudah benar.
String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null;

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Email wajib diisi';
  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return valid ? null : 'Format email tidak benar';
}

String? validatePassword(String? value) =>
    (value ?? '').length < 6 ? 'Kata sandi minimal 6 karakter' : null;
