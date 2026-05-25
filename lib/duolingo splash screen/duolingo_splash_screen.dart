import 'package:flutter/material.dart';

class DuolingoSplashScreen extends StatefulWidget {
  const DuolingoSplashScreen({super.key});

  @override
  State<DuolingoSplashScreen> createState() => _DuolingoSplashScreenState();
}

class _DuolingoSplashScreenState extends State<DuolingoSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _bobController;

  late final Animation<double> _pupilScaleY;
  late final Animation<double> _beakScale;
  late final Animation<double> _eyeShineOpacity;
  late final Animation<double> _bodyScaleY;
  late final Animation<double> _bodyScaleX;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textOffset;
  late final Animation<double> _bobY;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // 0.00–0.12: pupils open (scaleY 0 → 1)
    _pupilScaleY = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.00, 0.12, curve: Curves.elasticOut),
      ),
    );

    // 0.10–0.22: beak pops in (scale 0 → 1)
    _beakScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.10, 0.22, curve: Curves.elasticOut),
      ),
    );

    // 0.18–0.28: eye shines fade in
    _eyeShineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.18, 0.28, curve: Curves.easeOut),
      ),
    );

    // 0.24–0.52: body squash and stretch (scaleY)
    _bodyScaleY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.78), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.78, end: 1.10), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.10, end: 0.97), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.97, end: 1.0), weight: 15),
    ]).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.24, 0.52),
      ),
    );

    // 0.24–0.52: body squash and stretch (scaleX, inverse)
    _bodyScaleX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 0.93), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.93, end: 1.02), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.02, end: 1.0), weight: 15),
    ]).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.24, 0.52),
      ),
    );

    // 0.38–0.55: "duolingo" text fades up
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.38, 0.55, curve: Curves.easeOut),
      ),
    );

    _textOffset = Tween<Offset>(
      begin: const Offset(0.0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.38, 0.55, curve: Curves.easeOut),
      ),
    );

    // Bob: gentle -8px up/down loop after main animation
    _bobY = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(
        parent: _bobController,
        curve: Curves.easeInOut,
      ),
    );

    _mainController.forward().then((_) {
      if (mounted) _bobController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _bobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF58CC02),
      body: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _bobController]),
        builder: (context, _) {
          return ColoredBox(
            color: const Color(0xFF58CC02),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: Transform.translate(
                    offset: Offset(0, _bobY.value),
                    child: Transform.scale(
                      scaleX: _bodyScaleX.value,
                      scaleY: _bodyScaleY.value,
                      child: CustomPaint(
                        size: const Size(240, 260),
                        painter: _OwlPainter(
                          pupilScaleY: _pupilScaleY.value,
                          beakScale: _beakScale.value,
                          eyeShineOpacity: _eyeShineOpacity.value,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 80,
                  left: 0,
                  right: 0,
                  child: FractionalTranslation(
                    translation: _textOffset.value,
                    child: Opacity(
                      opacity: _textOpacity.value,
                      child: const Text(
                        'duolingo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OwlPainter extends CustomPainter {
  final double pupilScaleY;
  final double beakScale;
  final double eyeShineOpacity;

  const _OwlPainter({
    required this.pupilScaleY,
    required this.beakScale,
    required this.eyeShineOpacity,
  });

  static const double _eyeRadius = 29.0;
  static const double _pupilRadius = 17.5;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final headCy = size.height * 0.43;

    _paintEarTuft(canvas, cx - 54, headCy - 68, -15);
    _paintEarTuft(canvas, cx + 54, headCy - 68, 15);

    // Head
    final headPaint = Paint()..color = const Color(0xFF58C400);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, headCy),
        width: 162,
        height: 152,
      ),
      headPaint,
    );

    // Belly patch — lighter green, 35% opacity
    final bellyPaint = Paint()
      ..color = const Color(0xFF7FE030).withValues(alpha: 0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, headCy + 42),
        width: 108,
        height: 78,
      ),
      bellyPaint,
    );

    final eyeCy = headCy - 14.0;
    final leftEyeCx = cx - 40.0;
    final rightEyeCx = cx + 40.0;
    // pupils shifted inward
    final leftPupilCx = leftEyeCx + 5.0;
    final rightPupilCx = rightEyeCx - 5.0;

    // White eye sclera
    final scleraPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(leftEyeCx, eyeCy), _eyeRadius, scleraPaint);
    canvas.drawCircle(Offset(rightEyeCx, eyeCy), _eyeRadius, scleraPaint);

    // Pupils — scaleY 0→1 (eyes opening)
    final pupilPaint = Paint()..color = const Color(0xFF3D3020);

    if (pupilScaleY > 0) {
      canvas.save();
      canvas.translate(leftPupilCx, eyeCy);
      canvas.scale(1.0, pupilScaleY);
      canvas.drawCircle(Offset.zero, _pupilRadius, pupilPaint);
      canvas.restore();

      canvas.save();
      canvas.translate(rightPupilCx, eyeCy);
      canvas.scale(1.0, pupilScaleY);
      canvas.drawCircle(Offset.zero, _pupilRadius, pupilPaint);
      canvas.restore();
    }

    // Eye shines — two per eye, fade in independently
    if (eyeShineOpacity > 0) {
      final shinePaint = Paint()
        ..color = Colors.white.withValues(alpha: eyeShineOpacity);
      // left eye shines
      canvas.drawCircle(Offset(leftPupilCx + 4, eyeCy - 6), 5.5, shinePaint);
      canvas.drawCircle(Offset(leftPupilCx - 6, eyeCy + 5), 3.0, shinePaint);
      // right eye shines
      canvas.drawCircle(Offset(rightPupilCx + 4, eyeCy - 6), 5.5, shinePaint);
      canvas.drawCircle(Offset(rightPupilCx - 6, eyeCy + 5), 3.0, shinePaint);
    }

    // Beak — scales from 0, pivot at beak center
    if (beakScale > 0) {
      canvas.save();
      canvas.translate(cx, headCy + 12);
      canvas.scale(beakScale, beakScale);
      _paintBeak(canvas);
      canvas.restore();
    }
  }

  void _paintEarTuft(Canvas canvas, double x, double y, double degrees) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(degrees * 3.14159265358979 / 180.0);
    final paint = Paint()..color = const Color(0xFF4CAD00);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(-13, -34)
      ..lineTo(13, -34)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _paintBeak(Canvas canvas) {
    // Lower beak — orange
    final lowerPaint = Paint()..color = const Color(0xFFFF9500);
    final lowerPath = Path()
      ..moveTo(-18, 2)
      ..quadraticBezierTo(0, 22, 18, 2)
      ..close();
    canvas.drawPath(lowerPath, lowerPaint);

    // Upper beak — lighter orange highlight
    final upperPaint = Paint()..color = const Color(0xFFFFBA40);
    final upperPath = Path()
      ..moveTo(-18, 2)
      ..quadraticBezierTo(0, -15, 18, 2)
      ..close();
    canvas.drawPath(upperPath, upperPaint);
  }

  @override
  bool shouldRepaint(_OwlPainter oldDelegate) {
    return oldDelegate.pupilScaleY != pupilScaleY ||
        oldDelegate.beakScale != beakScale ||
        oldDelegate.eyeShineOpacity != eyeShineOpacity;
  }
}
