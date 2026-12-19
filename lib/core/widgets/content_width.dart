import 'package:flutter/material.dart';

/// Membatasi lebar kolom isi pada layar lebar supaya tata letak ponsel
/// tidak meregang tanpa desain tengah (keputusan D11).
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
