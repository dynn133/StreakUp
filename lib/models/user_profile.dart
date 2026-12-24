/// Data tambahan pengguna yang disimpan di Firestore. Nama dan emailnya ada di
/// Firebase Authentication (lihat AppUser).
class UserProfile {
  const UserProfile({required this.username, required this.age});

  final String username;
  final int age;

  /// Mengembalikan null bila pengguna belum pernah mengisinya.
  static UserProfile? fromMap(Map<String, Object?>? map) {
    final username = map?['username'];
    final age = map?['age'];
    if (username is! String || age is! int) return null;
    return UserProfile(username: username, age: age);
  }

  Map<String, Object?> toMap() => {'username': username, 'age': age};
}
