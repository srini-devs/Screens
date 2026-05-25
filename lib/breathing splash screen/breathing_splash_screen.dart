import 'dart:math' as math;
import 'package:flutter/material.dart';

// Colours
const Color _kOrange    = Color(0xFFE8703A);
const Color _kPeach     = Color(0xFFEE8C72);
const Color _kFaceColor = Color(0xFF3D2E22);
const Color _kBg        = Colors.white;

// Timing
const Duration _kHalfCycle = Duration(milliseconds: 3000);
const Duration _kColorFade = Duration(milliseconds: 500);
const Duration _kTextFade  = Duration(milliseconds: 300);

// Wave geometry — fractions of screen height
const double _kWaveRest  = 0.72;
const double _kAmplitude = 0.37;

class BreathingSplashScreen extends StatefulWidget {
  const BreathingSplashScreen({super.key});

  @override
  State<BreathingSplashScreen> createState() => _BreathingSplashScreenState();
}

class _BreathingSplashScreenState extends State<BreathingSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _breathIn   = true;
  int  _halfCycles = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _kHalfCycle);
    _ctrl.addStatusListener(_onPhaseEnd);
    _ctrl.forward();
  }

  void _onPhaseEnd(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _halfCycles++;
    setState(() {
      _breathIn = _halfCycles.isEven;
    });
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _kBg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final sineVal = _breathIn
              ? math.sin(_ctrl.value * math.pi / 2)
              : math.cos(_ctrl.value * math.pi / 2);
          final waveDomePeak =
              sz.height * (_kWaveRest - sineVal * _kAmplitude);

          return Stack(
            children: [
              // 1. Colour-animated wave blob
              TweenAnimationBuilder<Color?>(
                key: ValueKey<bool>(_breathIn),
                tween: ColorTween(
                  begin: _breathIn ? _kPeach  : _kOrange,
                  end:   _breathIn ? _kOrange : _kPeach,
                ),
                duration: _kColorFade,
                builder: (ctx, color, _) => CustomPaint(
                  size: sz,
                  painter: _WavePainter(
                    domePeakY: waveDomePeak,
                    color: color ?? (_breathIn ? _kOrange : _kPeach),
                  ),
                ),
              ),

              // 2. Face — inside the blob, just below the curved edge
              Positioned(
                left: 0,
                right: 0,
                top: waveDomePeak + sz.width * 0.14,
                child: Center(
                  child: CustomPaint(
                    size: Size(sz.width * 0.28, sz.height * 0.065),
                    painter: const _FacePainter(color: _kFaceColor),
                  ),
                ),
              ),

              // 3. Breathing label — cross-fades on phase switch
              Positioned(
                top: sz.height * 0.065,
                left: 0,
                right: 0,
                child: AnimatedSwitcher(
                  duration: _kTextFade,
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: Text(
                    _breathIn ? 'Breathe in' : 'Breathe out',
                    key: ValueKey<bool>(_breathIn),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: _kFaceColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double domePeakY;
  final Color  color;
  const _WavePainter({required this.domePeakY, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final edgeY  = domePeakY + radius;

    final path = Path()
      ..moveTo(-4, edgeY)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(size.width / 2, edgeY),
          radius: radius,
        ),
        math.pi,  // start: left edge of circle
        math.pi,  // sweep: +π clockwise in Y-down = upward dome ✓
        false,
      )
      ..lineTo(size.width + 4, size.height + 4)
      ..lineTo(-4, size.height + 4)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.domePeakY != domePeakY || old.color != color;
}

class _FacePainter extends CustomPainter {
  final Color color;
  const _FacePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.030;

    final eyeW   = w * 0.20;
    final eyeH   = h * 0.30;
    final leftX  = w * 0.27;
    final rightX = w * 0.73;
    final eyeY   = h * 0.34;

    // Left eye — arch upward (control point at smaller Y = higher on screen)
    canvas.drawPath(
      Path()
        ..moveTo(leftX - eyeW / 2, eyeY)
        ..quadraticBezierTo(leftX, eyeY - eyeH, leftX + eyeW / 2, eyeY),
      paint,
    );

    // Right eye
    canvas.drawPath(
      Path()
        ..moveTo(rightX - eyeW / 2, eyeY)
        ..quadraticBezierTo(rightX, eyeY - eyeH, rightX + eyeW / 2, eyeY),
      paint,
    );

    // Smile — arch downward (control point at larger Y = lower on screen)
    paint.strokeWidth = w * 0.026;
    final smileW   = w * 0.22;
    final smileY   = h * 0.66;
    final smileArc = h * 0.22;

    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - smileW / 2, smileY)
        ..quadraticBezierTo(w / 2, smileY + smileArc, w / 2 + smileW / 2, smileY),
      paint,
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.color != color;
}
