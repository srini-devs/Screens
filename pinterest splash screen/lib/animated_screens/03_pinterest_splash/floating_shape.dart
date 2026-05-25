import 'dart:math';
import 'package:flutter/material.dart';

class FloatingShape extends StatelessWidget {
  final Animation<double> entrance;
  final Animation<double> loop;
  final double entranceDelay;
  final double phase;
  final double baseRotation;
  final double size;
  final CustomPainter painter;

  const FloatingShape({
    super.key,
    required this.entrance,
    required this.loop,
    required this.entranceDelay,
    required this.phase,
    required this.baseRotation,
    required this.size,
    required this.painter,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([entrance, loop]),
      builder: (context, _) {
        // Entrance — staggered 0.55-wide window per shape
        final t = ((entrance.value - entranceDelay) / 0.55).clamp(0.0, 1.0);
        final eased = Curves.easeOutBack.transform(t);
        final entranceScale = 0.4 + 0.6 * eased;
        final entranceOpacity = Curves.easeOut.transform(t).clamp(0.0, 1.0);
        final entranceDriftY = (1.0 - t) * 14.0;

        // Loop — gentle sine wobble with per-shape phase offset
        final loopAngle = (loop.value + phase) * 2 * pi;
        final floatY = sin(loopAngle) * 5.0;
        final wobbleScale = 1.0 + sin(loopAngle) * 0.04;
        final wobbleRotate = sin(loopAngle * 0.5) * 0.06;

        return Opacity(
          opacity: entranceOpacity,
          child: Transform.translate(
            offset: Offset(0, entranceDriftY + floatY),
            child: Transform.rotate(
              angle: baseRotation + wobbleRotate,
              child: Transform.scale(
                scale: entranceScale * wobbleScale,
                child: CustomPaint(
                  size: Size(size, size),
                  painter: painter,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
