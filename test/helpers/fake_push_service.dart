import 'dart:async';

import 'package:kebiasaanku/services/push_service.dart';

class FakePushService implements PushService {
  final controller = StreamController<PushMessage>.broadcast();
  String? activeUid;

  @override
  Stream<PushMessage> get messages => controller.stream;

  @override
  Future<void> start(String uid) async => activeUid = uid;

  @override
  Future<void> stop() async => activeUid = null;
}
