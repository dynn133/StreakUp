import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/app_user.dart';
import 'package:kebiasaanku/services/firebase_auth_service.dart';
import 'package:kebiasaanku/state/auth_state.dart';

import '../helpers/fake_auth_service.dart';

void main() {
  test('sesi yang tersimpan langsung dipakai', () async {
    const user = AppUser(uid: 'u1', email: 'a@contoh.com');
    final state = AuthState(FakeAuthService(current: user));
    expect(state.ready, isFalse);
    await pumpEventQueue();
    expect(state.ready, isTrue);
    expect(state.user, user);
  });

  test('signIn berhasil lalu signOut', () async {
    final state = AuthState(FakeAuthService());
    await pumpEventQueue();
    expect(await state.signIn('a@contoh.com', 'rahasia'), isTrue);
    await pumpEventQueue();
    expect(state.user?.email, 'a@contoh.com');
    await state.signOut();
    await pumpEventQueue();
    expect(state.isSignedIn, isFalse);
  });

  test('signIn gagal menampilkan pesan dan menghentikan loading', () async {
    final state = AuthState(FakeAuthService(error: 'Ditolak'));
    expect(await state.signIn('a@contoh.com', 'rahasia'), isFalse);
    expect(state.isSignedIn, isFalse);
    expect(state.error, 'Ditolak');
    expect(state.loading, isFalse);
  });

  test('akun tidak ada dan kata sandi salah diberi pesan yang sama', () {
    expect(
      authErrorMessage('user-not-found'),
      authErrorMessage('wrong-password'),
    );
    expect(authErrorMessage('kode-baru'), contains('kode-baru'));
  });
}
