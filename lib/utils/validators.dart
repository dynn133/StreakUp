/// Pemeriksa isian form. Hasil null berarti isian sudah benar.
String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null;

/// Username disimpan dengan huruf kecil semua.
String cleanUsername(String value) => value.trim().toLowerCase();

/// Aturan yang sama juga diperiksa server lewat firestore.rules.
String? validateUsername(String? value) {
  final username = cleanUsername(value ?? '');
  if (username.isEmpty) return 'Username wajib diisi';
  return RegExp(r'^[a-z0-9_.]{3,20}$').hasMatch(username)
      ? null
      : 'Isi 3 sampai 20 huruf, angka, titik, atau garis bawah';
}

String? validateAge(String? value) {
  if ((value ?? '').isEmpty) return 'Umur wajib diisi';
  final age = int.tryParse(value!);
  return age != null && age >= 5 && age <= 120
      ? null
      : 'Umur harus 5 sampai 120 tahun';
}

String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Email wajib diisi';
  final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return valid ? null : 'Format email tidak benar';
}

String? validatePassword(String? value) =>
    (value ?? '').length < 6 ? 'Kata sandi minimal 6 karakter' : null;
