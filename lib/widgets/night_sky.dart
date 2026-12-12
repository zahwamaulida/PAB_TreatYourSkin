import 'package:flutter/material.dart';

/// Latar langit malam dengan bulan dan bintang, dipakai sebagai header.
class NightSky extends StatelessWidget {
  final Widget child;
  final List<Color> colors;

  const NightSky({
    super.key,
    required this.child,
    this.colors = const [Color(0xFF3F2540), Color(0xFF8A4F6E)],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SkyPainter())),
          child,
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final star = Paint()..color = Colors.white.withAlpha(170);
    const pts = <List<double>>[
      [0.08, 0.20, 1.6], [0.24, 0.58, 1.2], [0.40, 0.14, 1.4],
      [0.55, 0.72, 1.0], [0.66, 0.30, 1.8], [0.80, 0.70, 1.2],
      [0.93, 0.62, 1.4], [0.34, 0.86, 1.0], [0.05, 0.82, 1.3],
    ];
    for (final p in pts) {
      canvas.drawCircle(Offset(size.width * p[0], size.height * p[1]), p[2], star);
    }

    final c = Offset(size.width * 0.86, size.height * 0.26);
    final r = size.height * 0.13;
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(Rect.fromCircle(center: c.translate(r * 0.55, -r * 0.3), radius: r * 0.9)),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFF6E3B4));

    canvas.drawCircle(Offset(size.width * 0.12, size.height * 1.02), size.height * 0.5,
        Paint()..color = Colors.white.withAlpha(14));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
