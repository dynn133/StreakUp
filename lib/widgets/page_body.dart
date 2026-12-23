import 'package:flutter/material.dart';

/// Isi halaman yang bisa digulir. Lebarnya dibatasi 600 agar tetap nyaman
/// dibaca pada tablet atau saat HP dimiringkan.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: children,
          ),
        ),
      ),
    );
  }
}
