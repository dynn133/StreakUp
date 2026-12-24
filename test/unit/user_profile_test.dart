import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/user_profile.dart';

void main() {
  test('profil bolak-balik dari dan ke Firestore', () {
    const profile = UserProfile(username: 'udin', age: 20);
    final copy = UserProfile.fromMap({...profile.toMap(), 'fcm_token': 't'});
    expect(copy?.username, 'udin');
    expect(copy?.age, 20);
  });

  test('null bila dokumen belum ada atau belum lengkap', () {
    expect(UserProfile.fromMap(null), isNull);
    expect(UserProfile.fromMap({'fcm_token': 't'}), isNull);
    expect(UserProfile.fromMap({'username': 'udin', 'age': '20'}), isNull);
  });
}
