import 'package:flutter/material.dart';

/// Menjalankan [save]. Bila gagal, pesan ditampilkan dan hasilnya false.
Future<bool> saveOrWarn(
  BuildContext context,
  Future<void> Function() save,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await save();
    return true;
  } catch (e) {
    debugPrint('Gagal menyimpan: $e');
    messenger.showSnackBar(
      const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
    );
    return false;
  }
}
