import 'dart:math';
import 'package:flutter/material.dart';
import 'floating_shape.dart';
import 'shape_painters.dart';

class PinterestSplashScreen extends StatefulWidget {
  const PinterestSplashScreen({super.key});

  @override
  State<PinterestSplashScreen> createState() => _PinterestSplashScreenState();
}

class _PinterestSplashScreenState extends State<PinterestSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _loop;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutBack),
      ),
    );

    _entrance.forward();
    _loop.repeat();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([_entrance, _loop]),
        builder: (context, _) {
          final screen = MediaQuery.of(context).size;
          final cx = screen.width / 2;
          final cy = screen.height * 0.42;
          final orbitR = screen.width * 0.28;

          Offset orbit(double deg, double scale) {
            final rad = deg * pi / 180;
            return Offset(
              cx + cos(rad) * orbitR * scale,
              cy + sin(rad) * orbitR * scale,
            );
          }

          Widget floatingAt(
            Offset center,
            double sz,
            CustomPainter painter,
            double delay,
            double phase,
            double rot,
          ) {
            return Positioned(
              left: center.dx - sz / 2,
              top: center.dy - sz / 2,
              child: FloatingShape(
                entrance: _entrance,
                loop: _loop,
                entranceDelay: delay,
                phase: phase,
                baseRotation: rot,
                size: sz,
                painter: painter,
              ),
            );
          }

          final breathScale = 1.0 + sin(_loop.value * 2 * pi) * 0.015;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1 · Star      –135°  r×1.00  46px  #F4B6CE
              floatingAt(orbit(-135, 1.00), 46,
                  const StarPainter(color: Color(0xFFF4B6CE)), 0.10, 0.00, -0.15),
              // 2 · Clover    –55°   r×0.95  44px  #7CB342
              floatingAt(orbit(-55, 0.95), 44,
                  const CloverPainter(color: Color(0xFF7CB342)), 0.18, 0.20, 0.20),
              // 3 · Sparkle   –175°  r×0.78  34px  #8E7CC3
              floatingAt(orbit(-175, 0.78), 34,
                  const SparklePainter(color: Color(0xFF8E7CC3)), 0.05, 0.45, 0.00),
              // 4 · Pushpin   –90°   r×0.72  42px  #E74C5C
              floatingAt(orbit(-90, 0.72), 42,
                  const PushpinPainter(color: Color(0xFFE74C5C)), 0.22, 0.65, 0.25),
              // 5 · Sunburst  –10°   r×0.85  40px  #E6CC3A
              floatingAt(orbit(-10, 0.85), 40,
                  const SunburstPainter(color: Color(0xFFE6CC3A)), 0.14, 0.80, -0.10),
              // Central logo
              Positioned(
                left: cx - 50,
                top: cy - 50,
                child: Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value * breathScale,
                    child: _buildLogo(context),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFE60023),
              child: const Center(
                child: Text(
                  'P',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'serif',
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
