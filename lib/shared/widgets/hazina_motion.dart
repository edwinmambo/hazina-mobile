import 'dart:math' as math;

import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Subtle entrance fade + 10px upward slide following Stitch DESIGN.md motion tokens
/// (`250ms`, `cubic-bezier(0.2, 0, 0, 1)`). Respects reduced-motion accessibility settings.
class HazinaFadeSlide extends StatelessWidget {
  const new({required this.child, this.index = 0, super.key});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) return child;

    final durationMs = 220 + (index.clamp(0, 6) * 35);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, inner) {
        return Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, (1 - value) * 10), child: inner),
        );
      },
    );
  }
}

/// Animated 112x112 circular pot progress ring matching Stitch `MemberHomeOptionB.html`.
class AnimatedCircularPotRing extends StatelessWidget {
  const new({
    required this.progress,
    required this.paidCount,
    required this.totalCount,
    this.size = 112,
    super.key,
  });

  final double progress;
  final int paidCount;
  final int totalCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? clamped : 0, end: clamped),
      duration: Duration(milliseconds: reduceMotion ? 0 : 620),
      curve: Curves.easeOutCubic,
      builder: (context, animatedRatio, _) {
        final pct = (animatedRatio * 100).round();
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _PotRingPainter(
                  progress: animatedRatio,
                  trackColor: colorScheme.surfaceContainerHighest,
                  activeColor: colorScheme.primary,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  Text(
                    '$paidCount/$totalCount paid',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PotRingPainter extends CustomPainter {
  const new({required this.progress, required this.trackColor, required this.activeColor});

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0.005) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_PotRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor;
  }
}

/// Smoothly animated linear progress bar matching Stitch rounded progress tracks.
class AnimatedProgressBar extends StatelessWidget {
  const new({required this.progress, this.height = 10, this.color, super.key});

  final double progress;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final clamped = progress.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? clamped : 0, end: clamped),
      duration: Duration(milliseconds: reduceMotion ? 0 : 480),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: val,
            minHeight: height,
            color: color ?? colorScheme.primary,
            backgroundColor: colorScheme.surfaceContainerHighest,
          ),
        );
      },
    );
  }
}
