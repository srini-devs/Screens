import 'package:flutter/material.dart';

const Color kBrandColor = Color(0xFFE50914);
const String kWord = 'NETFLIX';
const double kFontSize = 84.0;

const TextStyle kLetterStyle = TextStyle(
  color: kBrandColor,
  fontSize: kFontSize,
  fontWeight: FontWeight.w900,
  height: 1.0,
  letterSpacing: -2.0,
);

// Timing constants
const double _kHoldFirstUntil = 0.22; // "N" holds alone for 22% of total
const double _kPerLetter = 0.12;      // each letter's reveal window
const double _kStagger = 0.08;        // delay between successive letter starts

class NetflixSplashScreen extends StatefulWidget {
  const NetflixSplashScreen({super.key});

  @override
  State<NetflixSplashScreen> createState() => _NetflixSplashScreenState();
}

class _NetflixSplashScreenState extends State<NetflixSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<double> _letterWidths;
  late final double _totalWidth;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    // Pre-measure every character's width
    _letterWidths = kWord.split('').map((c) {
      final tp = TextPainter(
        text: TextSpan(text: c, style: kLetterStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      return tp.width;
    }).toList();
    _totalWidth = _letterWidths.reduce((a, b) => a + b);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Returns 0.0–1.0 reveal progress for letter at [index] given controller [t]
  double _revealFor(int index, double t) {
    if (index == 0) return 1.0;
    final start = _kHoldFirstUntil + (index - 1) * _kStagger;
    final end = start + _kPerLetter;
    final local = ((t - start) / (end - start)).clamp(0.0, 1.0);
    return Curves.easeOutCubic.transform(local);
  }

  // Horizontal shift so the visible portion stays centred as letters draw in.
  // At t=0 the row is shifted right by maxShift so "N" sits at screen centre.
  // The shift eases to 0 as the full word becomes visible.
  double _centerShift(double t) {
    const shiftWindowEnd =
        _kHoldFirstUntil + (kWord.length - 1) * _kStagger + _kPerLetter;
    final shiftProgress =
        ((t - _kHoldFirstUntil) / (shiftWindowEnd - _kHoldFirstUntil))
            .clamp(0.0, 1.0);
    final eased = Curves.easeInOutCubic.transform(shiftProgress);
    final maxShift = (_totalWidth - _letterWidths[0]) / 2;
    return maxShift * (1.0 - eased);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Transform.translate(
              offset: Offset(_centerShift(_controller.value), 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  kWord.length,
                  (i) => _RevealedLetter(
                    char: kWord[i],
                    reveal: _revealFor(i, _controller.value),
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

class _RevealedLetter extends StatelessWidget {
  final String char;
  final double reveal;
  const _RevealedLetter({required this.char, required this.reveal});

  @override
  Widget build(BuildContext context) {
    if (reveal >= 1.0) return Text(char, style: kLetterStyle);
    return ClipRect(
      clipper: _BottomUpClipper(reveal),
      child: Text(char, style: kLetterStyle),
    );
  }
}

// Clips from the bottom upward — bottom of the glyph appears first, top last.
// At reveal=0: top = size.height (nothing visible).
// At reveal=1: top = 0 (fully visible).
class _BottomUpClipper extends CustomClipper<Rect> {
  final double reveal;
  const _BottomUpClipper(this.reveal);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      0,
      size.height * (1.0 - reveal), // top edge descends as reveal grows
      size.width,
      size.height,
    );
  }

  @override
  bool shouldReclip(covariant _BottomUpClipper old) => old.reveal != reveal;
}
