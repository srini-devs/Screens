import 'dart:math' as math;
import 'package:flutter/material.dart';

const Color _kBg = Color(0xFF0D0D0D);
const double _kLogoSize = 240.0;

class ZestySplashScreen extends StatefulWidget {
  const ZestySplashScreen({super.key});

  @override
  State<ZestySplashScreen> createState() => _ZestySplashScreenState();
}

class _ZestySplashScreenState extends State<ZestySplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _entranceRotY;
  late final Animation<double> _entranceScale;
  late final Animation<double> _entranceDriftY;
  late final Animation<double> _fullRotY;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..forward();

    _entranceRotY = Tween<double>(begin: -0.65, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.00, 0.16, curve: Curves.easeOutCubic),
      ),
    );

    _entranceScale = Tween<double>(begin: 1.25, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.00, 0.16, curve: Curves.easeOutCubic),
      ),
    );

    _entranceDriftY = Tween<double>(begin: 60.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.00, 0.18, curve: Curves.easeOut),
      ),
    );

    _fullRotY = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.33, 0.92, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double _ddOpacity(double t) {
    if (t < 0.04) return 0.0;
    if (t < 0.16) return (t - 0.04) / 0.12;
    if (t < 0.30) return 1.0;
    if (t < 0.44) return 1.0 - (t - 0.30) / 0.14;
    if (t < 0.65) return 0.0;
    if (t < 0.78) return (t - 0.65) / 0.13;
    return 1.0;
  }

  double _floatY(double t) {
    if (t >= 0.16 && t < 0.33) {
      final phase = (t - 0.16) / 0.17;
      return math.sin(phase * 2 * math.pi) * 8.0;
    }
    if (t >= 0.92) {
      final phase = (t - 0.92) / 0.08;
      return math.sin(phase * math.pi) * 5.0;
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          final rotY = _entranceRotY.value + _fullRotY.value;
          final sz = MediaQuery.of(context).size;

          return Stack(
            children: [
              // Z logo
              Positioned(
                top: sz.height * 0.20 + _entranceDriftY.value + _floatY(t),
                left: 0,
                right: 0,
                child: Center(
                  child: Transform.scale(
                    scale: _entranceScale.value,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0012)
                        ..rotateY(rotY),
                      child: const SizedBox(
                        width: _kLogoSize,
                        height: _kLogoSize,
                        child: CustomPaint(painter: _ZPainter()),
                      ),
                    ),
                  ),
                ),
              ),
              // DoorDash badge
              Positioned(
                bottom: sz.height * 0.17,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _ddOpacity(t).clamp(0.0, 1.0),
                  child: const _DoorDashBadge(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DoorDashBadge extends StatelessWidget {
  const _DoorDashBadge();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'freshly brewed by',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 11.5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: const Size(20, 20),
              painter: _DdIconPainter(),
            ),
            const SizedBox(width: 7),
            const Text(
              'DOORDASH',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DdIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(w * 0.12, h * 0.06)
      ..lineTo(w * 0.58, h * 0.06)
      ..cubicTo(w * 1.04, h * 0.06, w * 1.04, h * 0.94, w * 0.58, h * 0.94)
      ..lineTo(w * 0.12, h * 0.94)
      ..lineTo(w * 0.52, h * 0.50)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _ZPainter extends CustomPainter {
  const _ZPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeW = w * 0.265;

    final zPath = Path()
      ..moveTo(w * 0.10, h * 0.23)
      ..quadraticBezierTo(w * 0.48, h * 0.14, w * 0.86, h * 0.24)
      ..quadraticBezierTo(w * 0.50, h * 0.50, w * 0.14, h * 0.76)
      ..quadraticBezierTo(w * 0.52, h * 0.86, w * 0.90, h * 0.77);

    // Layer 1 — ambient shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 1.08
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawPath(zPath, shadowPaint);

    // Layer 2 — main gradient body
    final gradientPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFBB00),
          Color(0xFFFF6600),
          Color(0xFFEE1188),
          Color(0xFF9900EE),
          Color(0xFF7700CC),
        ],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(zPath, gradientPaint);

    // Layer 3 — specular highlight (gloss on upper face of inflated tube)
    canvas.save();
    canvas.translate(-strokeW * 0.05, -strokeW * 0.16);
    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 0.35
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.62),
          Colors.white.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.0),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(zPath, highlightPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
