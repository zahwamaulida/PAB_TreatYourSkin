import 'package:flutter/material.dart';

/// Ilustrasi kemasan produk yang digambar lewat kode (tanpa file gambar).
class ProductArt extends StatelessWidget {
  final String type;
  final double size;
  const ProductArt({super.key, required this.type, this.size = 56});

  static Color tint(String type) {
    switch (type) {
      case 'cleanser':
        return const Color(0xFF7FB7A4);
      case 'exfoliant':
        return const Color(0xFFD9808E);
      case 'retinoid':
        return const Color(0xFFE0A24E);
      case 'serum':
        return const Color(0xFFF08A4B);
      case 'moisturizer':
        return const Color(0xFFB48CC8);
      case 'sunscreen':
        return const Color(0xFF6FB1D8);
      default:
        return const Color(0xFF9A8C99);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint(type).withAlpha(45),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(painter: _ArtPainter(type)),
    );
  }
}

class _ArtPainter extends CustomPainter {
  final String type;
  _ArtPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    RRect rr(double l, double t, double r, double b, double rad) =>
        RRect.fromLTRBR(l * s, t * s, r * s, b * s, Radius.circular(rad * s));

    final color = ProductArt.tint(type);
    final dark = Color.alphaBlend(Colors.black.withAlpha(70), color);
    final body = Paint()..color = color;
    final cap = Paint()..color = dark;
    final label = Paint()..color = Colors.white.withAlpha(225);

    switch (type) {
      case 'cleanser':
        canvas.drawRRect(rr(.30, .40, .70, .90, .08), body);
        canvas.drawRRect(rr(.45, .28, .55, .42, .02), cap);
        canvas.drawRRect(rr(.34, .20, .62, .29, .03), cap);
        canvas.drawRRect(rr(.58, .22, .72, .26, .02), cap);
        canvas.drawRRect(rr(.36, .55, .64, .78, .04), label);
        break;
      case 'exfoliant':
        canvas.drawRRect(rr(.30, .38, .70, .90, .07), body);
        canvas.drawRRect(rr(.42, .26, .58, .40, .02), body);
        canvas.drawRRect(rr(.38, .12, .62, .27, .03), cap);
        canvas.drawRRect(rr(.36, .52, .64, .78, .04), label);
        break;
      case 'retinoid':
      case 'serum':
        canvas.drawRRect(rr(.28, .50, .72, .90, .08), body);
        canvas.drawRRect(rr(.38, .40, .62, .52, .02), cap);
        canvas.drawRRect(rr(.43, .14, .57, .42, .06), cap);
        canvas.drawRRect(rr(.34, .62, .66, .80, .04), label);
        break;
      case 'moisturizer':
        canvas.drawRRect(rr(.16, .50, .84, .86, .10), body);
        canvas.drawRRect(rr(.12, .36, .88, .52, .05), cap);
        canvas.drawRRect(rr(.30, .62, .70, .76, .04), label);
        break;
      case 'sunscreen':
        final tube = Path()
          ..moveTo(.30 * s, .18 * s)
          ..lineTo(.70 * s, .18 * s)
          ..lineTo(.64 * s, .80 * s)
          ..lineTo(.36 * s, .80 * s)
          ..close();
        canvas.drawPath(tube, body);
        canvas.drawRRect(rr(.30, .12, .70, .20, .02), cap);
        canvas.drawRRect(rr(.38, .80, .62, .92, .03), cap);
        canvas.drawRRect(rr(.40, .38, .60, .62, .03), label);
        break;
      default:
        canvas.drawCircle(Offset(s / 2, s / 2), s * 0.3, body);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) => old.type != type;
}
