import 'dart:math';
import 'package:flutter/material.dart';

class StarPainter extends CustomPainter {
  final Color color;
  const StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outer = size.width / 2;
    final inner = outer * 0.42;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final a = -pi / 2 + i * pi / 5;
      final r = i.isEven ? outer : inner;
      final x = cx + cos(a) * r;
      final y = cy + sin(a) * r;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CloverPainter extends CustomPainter {
  final Color color;
  const CloverPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final off = size.width * 0.22;
    final r = size.width * 0.28;
    final p = Paint()..color = color;
    canvas.drawCircle(Offset(cx, cy - off), r, p);
    canvas.drawCircle(Offset(cx + off, cy), r, p);
    canvas.drawCircle(Offset(cx, cy + off), r, p);
    canvas.drawCircle(Offset(cx - off, cy), r, p);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: off * 2, height: off * 2),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SparklePainter extends CustomPainter {
  final Color color;
  const SparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final pinch = r * 0.18;
    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx + pinch, cy - pinch, cx + r, cy)
      ..quadraticBezierTo(cx + pinch, cy + pinch, cx, cy + r)
      ..quadraticBezierTo(cx - pinch, cy + pinch, cx - r, cy)
      ..quadraticBezierTo(cx - pinch, cy - pinch, cx, cy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PushpinPainter extends CustomPainter {
  final Color color;
  const PushpinPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final headR = size.width * 0.30;
    final headCy = size.height * 0.38;
    final p = Paint()..color = color;
    canvas.drawCircle(Offset(cx, headCy), headR, p);
    final pinTopY = headCy + headR * 0.7;
    final halfW = headR * 0.28;
    canvas.drawPath(
      Path()
        ..moveTo(cx - halfW, pinTopY)
        ..lineTo(cx + halfW, pinTopY)
        ..lineTo(cx, size.height * 0.98)
        ..close(),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SunburstPainter extends CustomPainter {
  final Color color;
  const SunburstPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outer = size.width / 2;
    final inner = outer * 0.48;
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final a = -pi / 2 + i * pi / 8;
      final r = i.isEven ? outer : inner;
      final x = cx + cos(a) * r;
      final y = cy + sin(a) * r;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
