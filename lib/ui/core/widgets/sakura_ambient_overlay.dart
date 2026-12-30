import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ambient Japanese cherry blossom overlay drawn behind interactions using
/// [IgnorePointer]. Renders a delicate sakura branch in the top-right corner
/// and gently falling, swaying notched petals across the screen.
class SakuraAmbientOverlay extends StatefulWidget {
  const SakuraAmbientOverlay({
    super.key,
    required this.child,
    required this.enabled,
  });

  final Widget child;
  final bool enabled;

  @override
  State<SakuraAmbientOverlay> createState() => _SakuraAmbientOverlayState();
}

class _SakuraAmbientOverlayState extends State<SakuraAmbientOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_SakuraPetal> _petals;

  @override
  void initState() {
    super.initState();
    _petals = _generatePetals(16);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    );
    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SakuraAmbientOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_SakuraPetal> _generatePetals(int count) {
    final rng = math.Random(26);
    return List.generate(count, (i) {
      // Most petals originate near the upper-right sakura branch zone and
      // drift gently down-left across the entire screen.
      final startX = 0.25 + rng.nextDouble() * 0.85;
      final startY = rng.nextDouble();
      return _SakuraPetal(
        seedX: startX,
        seedY: startY,
        size: 6.5 + rng.nextDouble() * 6.5,
        speed: i % 3 == 0 ? 2.0 : 1.0, // integer loops for seamless wrap
        swayAmp: 0.025 + rng.nextDouble() * 0.045,
        swayFreq: 1.0 + rng.nextInt(3).toDouble(),
        phase: rng.nextDouble() * math.pi * 2,
        driftLeft: 0.20 + rng.nextDouble() * 0.35,
        spinSpeed: (rng.nextBool() ? 1 : -1) * (1.0 + rng.nextInt(2).toDouble()),
        opacity: 0.30 + rng.nextDouble() * 0.34,
        shadeMix: rng.nextDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _SakuraPainter(
                      progress: _controller.value,
                      petals: _petals,
                      isDark: isDark,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SakuraPetal {
  const _SakuraPetal({
    required this.seedX,
    required this.seedY,
    required this.size,
    required this.speed,
    required this.swayAmp,
    required this.swayFreq,
    required this.phase,
    required this.driftLeft,
    required this.spinSpeed,
    required this.opacity,
    required this.shadeMix,
  });

  final double seedX;
  final double seedY;
  final double size;
  final double speed;
  final double swayAmp;
  final double swayFreq;
  final double phase;
  final double driftLeft;
  final double spinSpeed;
  final double opacity;
  final double shadeMix;
}

class _SakuraPainter extends CustomPainter {
  const _SakuraPainter({
    required this.progress,
    required this.petals,
    required this.isDark,
  });

  final double progress;
  final List<_SakuraPetal> petals;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    _paintCornerBranch(canvas, size);
    _paintFallingPetals(canvas, size);
  }

  /// Paints a delicate Japanese sakura branch silhouette in the top-right
  /// corner with tiny blossoms so falling petals feel anchored to the tree.
  void _paintCornerBranch(Canvas canvas, Size size) {
    final w = size.width;
    final branchColor = isDark
        ? const Color(0xFF8C6371).withValues(alpha: 0.30)
        : const Color(0xFF6B4249).withValues(alpha: 0.24);
    final blossomColor = isDark
        ? const Color(0xFFF0B2C5).withValues(alpha: 0.42)
        : const Color(0xFFF4B6C7).withValues(alpha: 0.58);
    final centerDotColor = isDark
        ? const Color(0xFFD97C98).withValues(alpha: 0.45)
        : const Color(0xFFB85472).withValues(alpha: 0.55);

    final mainTwig = Path()
      ..moveTo(w + 8, 18)
      ..quadraticBezierTo(w - 58, 44, w - 122, 26)
      ..quadraticBezierTo(w - 152, 18, w - 178, 36);

    final subTwig1 = Path()
      ..moveTo(w - 64, 34)
      ..quadraticBezierTo(w - 92, 68, w - 126, 86);

    final subTwig2 = Path()
      ..moveTo(w - 102, 29)
      ..quadraticBezierTo(w - 116, 12, w - 134, 4);

    final twigPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = branchColor;

    twigPaint.strokeWidth = 3.2;
    canvas.drawPath(mainTwig, twigPaint);
    twigPaint.strokeWidth = 2.0;
    canvas.drawPath(subTwig1, twigPaint);
    twigPaint.strokeWidth = 1.6;
    canvas.drawPath(subTwig2, twigPaint);

    final blossoms = <Offset, double>{
      Offset(w - 42, 30): 8.5,
      Offset(w - 78, 40): 7.0,
      Offset(w - 118, 28): 9.0,
      Offset(w - 168, 33): 6.5,
      Offset(w - 100, 68): 7.5,
      Offset(w - 124, 84): 6.0,
      Offset(w - 128, 9): 6.2,
    };

    final petalPaint = Paint()..color = blossomColor;
    final corePaint = Paint()..color = centerDotColor;

    blossoms.forEach((center, radius) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      for (var i = 0; i < 5; i++) {
        canvas.save();
        canvas.rotate(i * (math.pi * 2 / 5) + 0.3);
        _drawNotchedPetal(canvas, Offset(0, -radius * 0.65), radius * 0.9, petalPaint);
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, radius * 0.22, corePaint);
      canvas.restore();
    });
  }

  void _paintFallingPetals(Canvas canvas, Size size) {
    final lightA = const Color(0xFFF6B7C8);
    final lightB = const Color(0xFFE78FA9);
    final darkA = const Color(0xFFE9A8BC);
    final darkB = const Color(0xFFC4738D);

    for (final petal in petals) {
      final cycle = (petal.seedY + progress * petal.speed) % 1.0;
      final angle = progress * math.pi * 2 * petal.swayFreq + petal.phase;
      final sway = math.sin(angle) * petal.swayAmp;

      // Wrap cleanly past edges so petals never pop visibly.
      final y = (cycle * 1.18 - 0.09) * size.height;
      final xFrac = petal.seedX - cycle * petal.driftLeft + sway;
      final x = (xFrac % 1.25 - 0.12) * size.width;

      final rot = progress * math.pi * 2 * petal.spinSpeed + petal.phase;
      final flutter = 0.55 + 0.45 * math.cos(angle * 1.3);

      final baseColor = isDark
          ? Color.lerp(darkA, darkB, petal.shadeMix)!
          : Color.lerp(lightA, lightB, petal.shadeMix)!;

      // Gentle fade-in at top and fade-out near bottom.
      var edgeFade = 1.0;
      if (cycle < 0.08) edgeFade = cycle / 0.08;
      if (cycle > 0.90) edgeFade = (1.0 - cycle) / 0.10;

      final paint = Paint()
        ..color = baseColor.withValues(
          alpha: (petal.opacity * edgeFade * (isDark ? 0.78 : 1.0)).clamp(
            0.0,
            1.0,
          ),
        );

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      canvas.scale(1.0, flutter);
      _drawNotchedPetal(canvas, Offset.zero, petal.size, paint);
      canvas.restore();
    }
  }

  /// Draws a classic notched cherry blossom petal centered at [offset].
  void _drawNotchedPetal(
    Canvas canvas,
    Offset offset,
    double size,
    Paint paint,
  ) {
    final s = size;
    final path = Path()
      ..moveTo(offset.dx, offset.dy + s * 0.55)
      ..cubicTo(
        offset.dx - s * 0.72,
        offset.dy + s * 0.12,
        offset.dx - s * 0.58,
        offset.dy - s * 0.62,
        offset.dx - s * 0.14,
        offset.dy - s * 0.52,
      )
      ..lineTo(offset.dx, offset.dy - s * 0.30)
      ..lineTo(offset.dx + s * 0.14, offset.dy - s * 0.52)
      ..cubicTo(
        offset.dx + s * 0.58,
        offset.dy - s * 0.62,
        offset.dx + s * 0.72,
        offset.dy + s * 0.12,
        offset.dx,
        offset.dy + s * 0.55,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SakuraPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
