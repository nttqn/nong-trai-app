// 🪁 Thả diều: a paper kite drifting over the village in the daytime
// (core/farm_luck.dart). Drawn, not an emoji, so it looks the same on
// every phone and on the web.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The kite at the time [t] (seconds), drifting across a band [width]
/// wide. Tapping it calls [onTap].
class KiteLayer extends StatelessWidget {
  final ValueListenable<double> clock;
  final double width, top;
  final VoidCallback onTap;
  const KiteLayer({super.key, required this.clock, required this.width, required this.top, required this.onTap});

  static const w = 64.0, h = 104.0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
        valueListenable: clock,
        builder: (_, t, _) {
          final span = math.max(0.0, width - w - 16);
          final x = 8 + span * (.5 + .5 * math.sin(t * .17));
          final y = top + 18 * math.sin(t * .63) + 8 * math.sin(t * 1.7);
          return Positioned(
            left: x,
            top: y,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(width: w, height: h, child: CustomPaint(painter: _KitePainter(t))),
            ),
          );
        },
      );
}

class _KitePainter extends CustomPainter {
  final double t;
  _KitePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final tilt = .12 * math.sin(t * .9);
    canvas.save();
    canvas.translate(cx, 30);
    canvas.rotate(tilt);
    // the string, down and off to the side
    final string = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        Path()
          ..moveTo(0, 6)
          ..quadraticBezierTo(18, 40, 30, 74),
        string);
    // the tail with its bows
    final tail = Path()..moveTo(0, 26);
    for (var i = 1; i <= 6; i++) {
      final y = 26 + i * 8.0;
      tail.lineTo(7 * math.sin(t * 3 + i * .9), y);
    }
    canvas.drawPath(
        tail,
        Paint()
          ..color = const Color(0xFF6D4C2F)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke);
    for (var i = 1; i <= 3; i++) {
      final y = 26 + i * 16.0;
      final bx = 7 * math.sin(t * 3 + i * 2 * .9);
      final bow = Paint()..color = i.isOdd ? const Color(0xFFE53935) : const Color(0xFFFFC107);
      canvas.drawPath(
          Path()
            ..moveTo(bx, y)
            ..lineTo(bx - 6, y - 3)
            ..lineTo(bx - 6, y + 3)
            ..close()
            ..moveTo(bx, y)
            ..lineTo(bx + 6, y - 3)
            ..lineTo(bx + 6, y + 3)
            ..close(),
          bow);
    }
    // the sail: four panels
    const top = Offset(0, -26), right = Offset(21, -4), bottom = Offset(0, 26), left = Offset(-21, -4), mid = Offset(0, -4);
    void panel(Offset a, Offset b, Color c) => canvas.drawPath(
        Path()
          ..moveTo(mid.dx, mid.dy)
          ..lineTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..close(),
        Paint()..color = c);
    panel(top, right, const Color(0xFFE53935));
    panel(right, bottom, const Color(0xFFFFC107));
    panel(bottom, left, const Color(0xFFE53935));
    panel(left, top, const Color(0xFFFFC107));
    final frame = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(right.dx, right.dy)
          ..lineTo(bottom.dx, bottom.dy)
          ..lineTo(left.dx, left.dy)
          ..close(),
        frame);
    canvas.drawLine(top, bottom, frame);
    canvas.drawLine(left, right, frame);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KitePainter old) => old.t != t;
}
