import 'dart:math' as math;
import 'package:flutter/material.dart';

const Color _kGreen = Color(0xFF1DB954);
const Color _kBg = Color(0xFF000000);
const double _kLogoSize = 120.0;
const double _kMaxBarH = 48.0;
const double _kMinBarH = 6.0;
const double _kFullSweep = 90.0 * math.pi / 180.0;

class SpotifySplashScreen extends StatefulWidget {
  const SpotifySplashScreen({super.key});

  @override
  State<SpotifySplashScreen> createState() => _SpotifySplashScreenState();
}

class _SpotifySplashScreenState extends State<SpotifySplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _loop;

  late final Animation<double> _circleOpacity;
  late final Animation<double> _logoScale;

  late final Animation<double> _arc1Sweep;
  late final Animation<double> _arc2Sweep;
  late final Animation<double> _arc3Sweep;
  late final Animation<double> _arc1Opacity;
  late final Animation<double> _arc2Opacity;
  late final Animation<double> _arc3Opacity;

  late final Animation<double> _textOpacity;
  late final Animation<double> _textScale;

  late final List<Animation<double>> _barEntrance;

  @override
  void initState() {
    super.initState();

    // 2000ms fits the full sequence; all spec intervals scaled ×0.6
    // so absolute timing of each stage matches the original 1200ms intent.
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..forward();

    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _circleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.00, 0.13, curve: Curves.easeOut),
      ),
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.00, 0.40, curve: Curves.elasticOut),
      ),
    );

    // Arc wipe — spec Interval(0.50,0.85), (0.58,0.93), (0.66,1.01) each ×0.6
    _arc1Sweep = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.30, 0.51, curve: Curves.easeOut),
      ),
    );
    _arc2Sweep = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.35, 0.56, curve: Curves.easeOut),
      ),
    );
    _arc3Sweep = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.40, 0.61, curve: Curves.easeOut),
      ),
    );

    // Arc opacity — spec Interval(0.50,0.68), (0.58,0.76), (0.66,0.84) each ×0.6
    _arc1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.30, 0.41, curve: Curves.easeOut),
      ),
    );
    _arc2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.35, 0.46, curve: Curves.easeOut),
      ),
    );
    _arc3Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.40, 0.50, curve: Curves.easeOut),
      ),
    );

    // Text — spec Interval(0.85,1.10) ×0.6 = (0.51,0.66)
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.51, 0.66, curve: Curves.easeOut),
      ),
    );
    _textScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.51, 0.66, curve: Curves.easeOut),
      ),
    );

    // Bars — spec Interval(1.10+i×0.06, +0.20) ×0.6 → start=0.66+i×0.036, dur=0.12
    _barEntrance = List.generate(5, (i) {
      final start = 0.66 + i * 0.036;
      final end = (start + 0.12).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _entrance,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    super.dispose();
  }

  double _barFraction(int i) {
    final v = _loop.value;
    if (i == 0 || i == 4) return 0.25 + v * 0.75;
    if (i == 1 || i == 3) return 1.0 - v * 0.70;
    return 0.50 + v * 0.40;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: AnimatedBuilder(
        animation: Listenable.merge([_entrance, _loop]),
        builder: (context, _) {
          final sz = MediaQuery.of(context).size;
          final cx = sz.width / 2;
          final cy = sz.height * 0.42;
          final breathScale = 1.0 + _loop.value * 0.025;

          return Stack(
            children: [
              // Green radial glow
              Positioned(
                left: cx - _kLogoSize * 1.6,
                top: cy - _kLogoSize * 1.6,
                child: Opacity(
                  opacity: _circleOpacity.value,
                  child: Container(
                    width: _kLogoSize * 3.2,
                    height: _kLogoSize * 3.2,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x591DB954), Colors.transparent],
                      ),
                    ),
                  ),
                ),
              ),
              // Green circle + arc wipe
              Positioned(
                left: cx - _kLogoSize / 2,
                top: cy - _kLogoSize / 2,
                child: Opacity(
                  opacity: _circleOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value * breathScale,
                    child: Container(
                      width: _kLogoSize,
                      height: _kLogoSize,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _kGreen,
                      ),
                      child: CustomPaint(
                        painter: _SpotifyLogoPainter(
                          arc1SweepProgress: _arc1Sweep.value,
                          arc2SweepProgress: _arc2Sweep.value,
                          arc3SweepProgress: _arc3Sweep.value,
                          arc1Opacity: _arc1Opacity.value,
                          arc2Opacity: _arc2Opacity.value,
                          arc3Opacity: _arc3Opacity.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // "Spotify" wordmark — fade + scale in after arcs
              Positioned(
                left: 0,
                right: 0,
                top: cy + 100,
                child: Opacity(
                  opacity: _textOpacity.value,
                  child: Transform.scale(
                    scale: _textScale.value,
                    child: const Center(
                      child: Text(
                        'Spotify',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Equalizer bars — enter after wordmark
              Positioned(
                bottom: sz.height * 0.12,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(5, (i) {
                      final targetH =
                          _kMinBarH + (_kMaxBarH - _kMinBarH) * _barFraction(i);
                      final barH =
                          math.max(1.0, targetH * _barEntrance[i].value);
                      return Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0.0 : 6.0),
                        child: Container(
                          width: 5,
                          height: barH,
                          decoration: BoxDecoration(
                            color: _kGreen,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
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

class _SpotifyLogoPainter extends CustomPainter {
  const _SpotifyLogoPainter({
    required this.arc1SweepProgress,
    required this.arc2SweepProgress,
    required this.arc3SweepProgress,
    required this.arc1Opacity,
    required this.arc2Opacity,
    required this.arc3Opacity,
  });

  final double arc1SweepProgress;
  final double arc2SweepProgress;
  final double arc3SweepProgress;
  final double arc1Opacity;
  final double arc2Opacity;
  final double arc3Opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final R = size.width / 2;
    final center = Offset(R, R);

    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: R)),
    );

    final arcCX = center.dx - R * 0.01;
    final arcCY = center.dy + R * 0.42;
    const startAngle = 220.0 * math.pi / 180.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = R * 0.15
      ..strokeCap = StrokeCap.round;

    paint.color = Colors.black.withValues(alpha: arc1Opacity);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(arcCX, arcCY), radius: R * 0.81),
      startAngle,
      _kFullSweep * arc1SweepProgress,
      false,
      paint,
    );

    paint.color = Colors.black.withValues(alpha: arc2Opacity);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(arcCX, arcCY), radius: R * 0.54),
      startAngle,
      _kFullSweep * arc2SweepProgress,
      false,
      paint,
    );

    paint.color = Colors.black.withValues(alpha: arc3Opacity);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(arcCX, arcCY), radius: R * 0.29),
      startAngle,
      _kFullSweep * arc3SweepProgress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpotifyLogoPainter old) =>
      old.arc1SweepProgress != arc1SweepProgress ||
      old.arc2SweepProgress != arc2SweepProgress ||
      old.arc3SweepProgress != arc3SweepProgress ||
      old.arc1Opacity != arc1Opacity ||
      old.arc2Opacity != arc2Opacity ||
      old.arc3Opacity != arc3Opacity;
}
