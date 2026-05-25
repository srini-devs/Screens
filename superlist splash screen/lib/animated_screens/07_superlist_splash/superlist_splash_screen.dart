import 'dart:async';
import 'package:flutter/material.dart';

// ── Brand colours ─────────────────────────────────────────────────────────────
const Color _kBg   = Colors.white;
const Color _kDark = Color(0xFF0C0C0C); // logo text + "Lists with"
const Color _kRed  = Color(0xFFE8503A); // "SuperPowers" + cursor + red squiggle
const Color _kBlue = Color(0xFF3B7DD4); // logo blue wavy underline

// ── Typewriter content ────────────────────────────────────────────────────────
//   Line 1 (dark): "Lists with"   — 10 chars
//   Line 2 (red):  "SuperPowers"  — 11 chars
//   Total chars typed:            — 21
const String _kLine1 = 'Lists with';
const String _kLine2 = 'SuperPowers';
const int    _kTotal = 21;

class SuperlistSplashScreen extends StatefulWidget {
  const SuperlistSplashScreen({super.key});

  @override
  State<SuperlistSplashScreen> createState() => _SuperlistSplashScreenState();
}

class _SuperlistSplashScreenState extends State<SuperlistSplashScreen>
    with TickerProviderStateMixin {

  // ── Typewriter state ─────────────────────────────────────────────────────
  int  _typed  = 0;
  bool _cursor = true;

  // ── Three animation controllers ──────────────────────────────────────────
  //
  //   _logoCtrl  — drives logo scale (1.0 → 2.2 → 1.0) and
  //                position (top-center → screen-center → top-center)
  //                Duration: 800 ms, runs once per cycle via .forward()
  //
  //   _textCtrl  — drives typed-text opacity (1.0 → 0.0 via .reverse())
  //                Instant restore via .value = 1.0 at cycle start
  //
  //   _decorCtrl — drives logo-decoration opacity (fade out then back in)
  //                Same instant-restore pattern
  //
  late final AnimationController _logoCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _decorCtrl;

  // Derived animations from _logoCtrl
  late final Animation<double>    _scaleAnim;
  late final Animation<Alignment> _alignAnim;

  Timer? _cursorTimer;

  // ── Text helpers ──────────────────────────────────────────────────────────
  String get _l1 => _kLine1.substring(0, _typed.clamp(0, 10));
  String get _l2 => _typed > 10
      ? _kLine2.substring(0, (_typed - 10).clamp(0, 11))
      : '';

  @override
  void initState() {
    super.initState();

    // ── Logo scale+position ──────────────────────────────────────────────
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Scale: 1.0 → 2.2 → 1.0 (up then back down in one .forward() pass)
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 2.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 2.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_logoCtrl);

    // Alignment: top-center → screen-center → top-center
    // Alignment(0, -0.42) places the widget centre at ≈ 29 % from top —
    // matching the small-logo rest position in the reference.
    _alignAnim = TweenSequence<Alignment>([
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: const Alignment(0, -0.42),
          end: Alignment.center,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: AlignmentTween(
          begin: Alignment.center,
          end: const Alignment(0, -0.42),
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_logoCtrl);

    // ── Typed-text fade ──────────────────────────────────────────────────
    // Starts at 1.0 (visible). .reverse() fades to 0 in 280 ms.
    // Reset instantly with .value = 1.0 at cycle start.
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 1.0,
    );

    // ── Logo-decoration fade ─────────────────────────────────────────────
    // Same instant-reset pattern as _textCtrl.
    _decorCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: 1.0,
    );

    _runSequence();
  }

  // ── Cursor blink timer ────────────────────────────────────────────────────
  void _startCursor() {
    _cursorTimer?.cancel();
    _cursorTimer = Timer.periodic(
      const Duration(milliseconds: 480),
      (_) {
        if (mounted) setState(() => _cursor = !_cursor);
      },
    );
  }

  Future<void> _w(int ms) => Future.delayed(Duration(milliseconds: ms));

  // ── Main animation sequence (loops forever) ───────────────────────────────
  //
  // Timeline per cycle (~3900 ms):
  //   0      Cursor blinks alone (420 ms)
  //   420    Typewriter: 21 chars × 62 ms = 1302 ms
  //   1722   Hold: cursor blinks on full text (640 ms)
  //   2362   Typed text fades out (280 ms)
  //   2642   Logo decoration fades out (180 ms)
  //   2822   Logo scales up+down (800 ms):
  //            0–400 ms  = scale up  +  align to center
  //            400 ms    = decoration fades IN (200 ms)
  //            400–800ms = scale down + align back to top
  //   3622   Brief pause (200 ms)
  //   3822   → restart
  //
  Future<void> _runSequence() async {
    while (mounted) {
      // ── Reset to start-of-cycle state ────────────────────────────────
      _logoCtrl.reset();
      _textCtrl.value  = 1.0; // instant: text fully visible
      _decorCtrl.value = 1.0; // instant: decoration fully visible
      if (mounted) setState(() { _typed = 0; _cursor = true; });
      _startCursor();

      // ── Phase 1: Cursor blinks alone ─────────────────────────────────
      await _w(420);

      // ── Phase 2: Typewriter ───────────────────────────────────────────
      for (int i = 1; i <= _kTotal; i++) {
        await _w(62);
        if (!mounted) return;
        setState(() => _typed = i);
      }

      // ── Phase 3: Hold ─────────────────────────────────────────────────
      await _w(640);

      // ── Phase 4: Fade out typed text ──────────────────────────────────
      _cursorTimer?.cancel();
      _textCtrl.reverse();
      await _w(280);

      // ── Phase 5a: Fade out logo decoration ────────────────────────────
      if (!mounted) return;
      _decorCtrl.reverse();
      await _w(180);

      // ── Phase 5b: Logo scales up → decoration fades IN → scales down ──
      if (!mounted) return;
      _logoCtrl.forward(); // TweenSequence drives full up-and-down in one pass

      await _w(420); // wait for scale peak (~mid-point of 800 ms)
      if (!mounted) return;
      _decorCtrl.forward(); // fade decoration back in at maximum scale

      await _w(380); // wait for scale-down to complete

      // ── Brief pause before restart ────────────────────────────────────
      await _w(200);
    }
  }

  @override
  void dispose() {
    _cursorTimer?.cancel();
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _decorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Stack(
        children: [
          // ── Logo (scale + position animated) ───────────────────────────
          //
          // IntrinsicWidth is passed as AnimatedBuilder's child so it is
          // built once and reused every frame — never rebuilt inside builder.
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _logoCtrl,
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Superlist',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _kDark,
                          letterSpacing: -0.4,
                        ),
                      ),
                      // Decoration: blue wavy line + red squiggle
                      FadeTransition(
                        opacity: _decorCtrl,
                        child: const CustomPaint(
                          // Size.fromHeight: 14 px tall, width = parent constraint
                          // (= text width, enforced by IntrinsicWidth + stretch)
                          size: Size.fromHeight(14),
                          painter: _LogoDecorationPainter(),
                        ),
                      ),
                    ],
                  ),
                ),
                builder: (ctx, logoChild) => Align(
                  alignment: _alignAnim.value,
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: logoChild,
                  ),
                ),
              ),
            ),
          ),

          // ── Typed text + blinking cursor ───────────────────────────────
          FadeTransition(
            opacity: _textCtrl,
            child: Center(
              child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      // ── Line 1: dark ────────────────────────────────────
                      TextSpan(
                        text: _l1,
                        style: const TextStyle(
                          fontSize:   34,
                          fontWeight: FontWeight.w700,
                          color:      _kDark,
                          height:     1.1,
                        ),
                      ),

                      // Cursor sits on line 1 while line 2 is not yet visible
                      if (_typed <= 10 && _cursor)
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: _Cursor(),
                        ),

                      // ── Line 2: red (appears after line 1 is complete) ──
                      if (_typed > 10) ...[
                        const TextSpan(text: '\n'),
                        TextSpan(
                          text: _l2,
                          style: const TextStyle(
                            fontSize:   34,
                            fontWeight: FontWeight.w700,
                            color:      _kRed,
                            height:     1.1,
                          ),
                        ),
                        // Cursor moves to end of line 2
                        if (_cursor)
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: _Cursor(),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Blinking cursor widget ─────────────────────────────────────────────────────
class _Cursor extends StatelessWidget {
  const _Cursor();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.5,
      height: 40,
      margin: const EdgeInsets.only(left: 1),
      color: _kRed,
    );
  }
}

// ── Logo decoration painter ───────────────────────────────────────────────────
//
// Draws two overlapping decorative strokes beneath "Superlist":
//   1. Blue wavy brushstroke underline — smooth S-curve via two cubic Béziers
//   2. Red squiggly wave — 5 quadratic Bézier arcs alternating up/down
//
class _LogoDecorationPainter extends CustomPainter {
  const _LogoDecorationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokePaint = Paint()
      ..strokeWidth = 1.8
      ..style       = PaintingStyle.stroke
      ..strokeCap   = StrokeCap.round;

    // ── Blue wavy underline ───────────────────────────────────────────────
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.38)
        ..cubicTo(
          w * 0.22, h * 0.02,
          w * 0.54, h * 0.74,
          w * 0.80, h * 0.28,
        )
        ..cubicTo(
          w * 0.88, h * 0.14,
          w * 0.94, h * 0.22,
          w,        h * 0.24,
        ),
      strokePaint..color = _kBlue,
    );

    // ── Red squiggly wave ─────────────────────────────────────────────────
    final redPath = Path()..moveTo(0, h * 0.76);
    const segs = 5;
    for (int i = 0; i < segs; i++) {
      final xMid  = w * (i + 0.5) / segs;
      final xEnd  = w * (i + 1.0) / segs;
      final yPeak = i.isEven ? h * 0.50 : h * 0.98;
      redPath.quadraticBezierTo(xMid, yPeak, xEnd, h * 0.76);
    }
    canvas.drawPath(redPath, strokePaint..color = _kRed);
  }

  @override
  bool shouldRepaint(_LogoDecorationPainter _) => false;
}
