import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/utils/app_info.dart';

void main() {
  test('versi di Profil sama dengan versi di pubspec.yaml', () {
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())?.group(1);
    expect(appVersion, version);
  });
}
