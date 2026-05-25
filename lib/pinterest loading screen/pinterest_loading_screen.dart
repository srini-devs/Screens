import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

// ── Brand colours ──────────────────────────────────────────────────────────────
const Color _kRed  = Color(0xFFE60023);
const Color _kDark = Color(0xFF111111);

const List<String> _kImages = [
  'assets/img1.png',
  'assets/img2.png',
  'assets/img3.png',
  'assets/img4.png',
];

// ── Card geometry ──────────────────────────────────────────────────────────────
class _Slot {
  final double dx, dy, rot;
  const _Slot(this.dx, this.dy, this.rot);

  static _Slot lerp(_Slot a, _Slot b, double t) => _Slot(
        a.dx + (b.dx - a.dx) * t,
        a.dy + (b.dy - a.dy) * t,
        a.rot + (b.rot - a.rot) * t,
      );
}

const _kSlots = [
  _Slot(-24.0,  20.0, -0.20), // slot 0 — back,   ~-11°
  _Slot(  8.0,   8.0,  0.13), // slot 1 — middle, ~+7°
  _Slot( 24.0, -14.0,  0.23), // slot 2 — front,  ~+13°
];

const _kExitSlot = _Slot(340.0, -260.0, 0.60);

// ── Timeline constants (ms) ────────────────────────────────────────────────────
const int _kTotal     = 4200;
const int _kSwap1At   = 1400;
const int _kSwap2At   = 2700;
const int _kSwapDur   = 450;
const int _kLine2Fade = 380;
const int _kFloatPer  = 2800;

// ── Screen ─────────────────────────────────────────────────────────────────────
class PinterestLoadingScreen extends StatefulWidget {
  const PinterestLoadingScreen({super.key});

  @override
  State<PinterestLoadingScreen> createState() => _PinterestLoadingScreenState();
}

class _PinterestLoadingScreenState extends State<PinterestLoadingScreen>
    with TickerProviderStateMixin {

  // Controllers
  late final AnimationController _progressCtrl;
  late final AnimationController _floatCtrl;
  late final AnimationController _swapCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _line2Ctrl;

  // Deck state
  List<int> _deck    = [0, 1, 2];
  int _nextImg       = 3;
  int _outgoing      = -1;
  bool _swapping     = false;
  int _phase         = 0;

  @override
  void initState() {
    super.initState();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _kTotal),
    );

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _kFloatPer),
    )..repeat();

    _swapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _kSwapDur),
    );

    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1.0,
    );

    _line2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _kLine2Fade),
    );

    _swapCtrl.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        setState(() {
          _swapping = false;
          _outgoing = -1;
        });
      }
    });

    _runSequence();
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _floatCtrl.dispose();
    _swapCtrl.dispose();
    _textCtrl.dispose();
    _line2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _w(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> _runSequence() async {
    _progressCtrl.forward(from: 0);
    _textCtrl.value = 1.0;

    // Phase 0: "Great Picks!" (1400ms)
    await _w(_kSwap1At);
    if (!mounted) return;
    setState(() => _phase = 1);
    _doSwap();

    // Phase 1: "Tuning your feed..." (1300ms)
    await _w(_kSwap2At - _kSwap1At);
    if (!mounted) return;
    setState(() => _phase = 2);
    _line2Ctrl.forward(from: 0);
    _doSwap();

    // Phase 2: hold until end
    await _w(_kTotal - _kSwap2At);
    if (!mounted) return;

    // Loop: reset all state
    setState(() {
      _phase    = 0;
      _deck     = [0, 1, 2];
      _nextImg  = 3;
      _outgoing = -1;
      _swapping = false;
    });
    _line2Ctrl.value = 0.0;
    _runSequence();
  }

  void _doSwap() {
    if (!mounted) return;
    final exitingImg = _deck[2];
    final newImg     = _nextImg % _kImages.length;
    _nextImg++;
    setState(() {
      _swapping = true;
      _outgoing = exitingImg;
      _deck     = [newImg, _deck[0], _deck[1]];
    });
    _swapCtrl.forward(from: 0);
  }

  Widget _buildCard(int imgIdx, double cardSize) {
    return Container(
      width:  cardSize,
      height: cardSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(cardSize * 0.10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(2, 4),
          ),
        ],
        image: DecorationImage(
          image: AssetImage(_kImages[imgIdx % _kImages.length]),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _placeCard(Widget child, _Slot slot, {double floatY = 0}) {
    return Transform.translate(
      offset: Offset(slot.dx, slot.dy + floatY),
      child: Transform.rotate(
        angle: slot.rot,
        child: child,
      ),
    );
  }

  List<Widget> _buildCardStack({
    required double cardSize,
    required double st,
    required double floatY,
  }) {
    final cards = <Widget>[];

    if (!_swapping) {
      for (int i = 0; i < 3; i++) {
        cards.add(Center(
          child: _placeCard(_buildCard(_deck[i], cardSize), _kSlots[i], floatY: floatY),
        ));
      }
    } else {
      // New back card (fades in)
      cards.add(Center(
        child: Opacity(
          opacity: st.clamp(0.0, 1.0),
          child: _placeCard(_buildCard(_deck[0], cardSize), _kSlots[0], floatY: floatY),
        ),
      ));
      // New middle card (was back → animates to middle)
      cards.add(Center(
        child: _placeCard(
          _buildCard(_deck[1], cardSize),
          _Slot.lerp(_kSlots[0], _kSlots[1], st),
          floatY: floatY,
        ),
      ));
      // New front card (was middle → animates to front)
      cards.add(Center(
        child: _placeCard(
          _buildCard(_deck[2], cardSize),
          _Slot.lerp(_kSlots[1], _kSlots[2], st),
          floatY: floatY,
        ),
      ));
      // Outgoing card (was front → flies to exit)
      if (_outgoing >= 0) {
        cards.add(Center(
          child: _placeCard(
            _buildCard(_outgoing, cardSize),
            _Slot.lerp(_kSlots[2], _kExitSlot, st),
            floatY: floatY,
          ),
        ));
      }
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final sz       = MediaQuery.of(context).size;
    final cardSize = sz.width * 0.54;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _progressCtrl, _floatCtrl, _swapCtrl,
          _textCtrl, _line2Ctrl,
        ]),
        builder: (ctx, _) {
          final floatY = math.sin(_floatCtrl.value * 2 * math.pi) * 10.0;

          final st = CurvedAnimation(
            parent: _swapCtrl,
            curve: Curves.easeInOutCubic,
          ).value;

          return Stack(
            children: [

              // ── Progress bar background ───────────────────────────────────
              Positioned(
                top: 0, left: 0, right: 0,
                child: Container(height: 3.5, color: const Color(0xFFEEEEEE)),
              ),

              // ── Progress bar fill ─────────────────────────────────────────
              Positioned(
                top: 0, left: 0, right: 0,
                child: FractionallySizedBox(
                  widthFactor: _progressCtrl.value,
                  alignment: Alignment.centerLeft,
                  child: Container(height: 3.5, color: _kRed),
                ),
              ),

              // ── Heading text ──────────────────────────────────────────────
              Positioned(
                top: sz.height * 0.14,
                left: sz.width * 0.08,
                right: sz.width * 0.08,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: Align(
                        key: ValueKey<int>(_phase == 0 ? 0 : 1),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _phase == 0 ? 'Great Picks!' : 'Tuning your feed...',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: _kDark,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ),
                    FadeTransition(
                      opacity: _line2Ctrl,
                      child: const Text(
                        'just for you!',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: _kDark,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Card stack ────────────────────────────────────────────────
              Positioned(
                top: sz.height * 0.37,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width:  cardSize + 80,
                    height: cardSize + 60,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: _buildCardStack(
                        cardSize: cardSize,
                        st: st,
                        floatY: floatY,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Pinterest logo ────────────────────────────────────────────
              Positioned(
                bottom: sz.height * 0.10,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset('assets/logo.jpg', width: 48, height: 48),
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}

