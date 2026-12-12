import 'package:flutter/material.dart';

/// Logo TreatYourSkin: tetesan serum dengan bulan sabit (skin cycling malam hari).
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _LogoPainter()));
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final rect = Offset.zero & s;

    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF5B3556), Color(0xFFD9808E)],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(w * 0.28)), bg);

    final cx = w * 0.5, top = h * 0.18, dh = h * 0.64, dw = w * 0.5;
    final drop = Path()
      ..moveTo(cx, top)
      ..cubicTo(cx + dw * 0.18, top + dh * 0.25, cx + dw * 0.5, top + dh * 0.45, cx + dw * 0.5, top + dh * 0.68)
      ..arcToPoint(Offset(cx - dw * 0.5, top + dh * 0.68),
          radius: Radius.circular(dw * 0.5), clockwise: true)
      ..cubicTo(cx - dw * 0.5, top + dh * 0.45, cx - dw * 0.18, top + dh * 0.25, cx, top)
      ..close();
    canvas.drawPath(drop, Paint()..color = Colors.white);

    final mc = Offset(cx, top + dh * 0.68);
    final r = dw * 0.28;
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: mc, radius: r)),
      Path()..addOval(Rect.fromCircle(center: mc.translate(r * 0.5, -r * 0.35), radius: r * 0.85)),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFD9808E));

    _spark(canvas, Offset(w * 0.80, h * 0.24), w * 0.075);
    _spark(canvas, Offset(w * 0.22, h * 0.30), w * 0.05);
  }

  void _spark(Canvas canvas, Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final ang = 3.14159265 / 4 * i - 3.14159265 / 2;
      final rad = i.isEven ? r : r * 0.28;
      final pt = Offset(c.dx + rad * _cos(ang), c.dy + rad * _sin(ang));
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = const Color(0xEBFFFFFF));
  }

  double _cos(double a) => Offset.fromDirection(a, 1).dx;
  double _sin(double a) => Offset.fromDirection(a, 1).dy;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
