/// Pengguna yang sedang masuk. Kata sandinya tidak pernah disimpan di sini.
class AppUser {
  const AppUser({required this.id, required this.name, required this.email});

  /// Id unik (uid) dari Firebase.
  final String id;
  final String name;
  final String email;
}
