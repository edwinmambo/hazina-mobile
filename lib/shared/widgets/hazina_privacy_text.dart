import 'dart:ui';

import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';

/// MySafaricom-style optical Gaussian blur over real financial digits
/// (instead of replacing numbers with ugly `••••` dot masks).
class HazinaPrivacyBlur extends StatelessWidget {
  const new({required this.blurred, required this.child, this.sigma = 7.5, super.key});

  final bool blurred;
  final Widget child;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final targetSigma = blurred ? sigma : 0.0;

    if (disableAnimations) {
      if (!blurred) return child;
      return ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: ExcludeSemantics(child: child),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: targetSigma),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (context, currentSigma, inner) {
        if (currentSigma < 0.08) return inner!;
        return ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: currentSigma, sigmaY: currentSigma),
          child: ExcludeSemantics(child: inner),
        );
      },
      child: child,
    );
  }
}

/// Convenience widget rendering formatted currency (e.g. `KES 12,500.00`)
/// through [HazinaPrivacyBlur] when [blurred] is enabled.
class HazinaMoneyText extends StatelessWidget {
  const new({
    required this.amount,
    required this.blurred,
    this.currency = 'KES',
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String amount;
  final bool blurred;
  final String currency;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final formatted = '$prefix${formatKes(amount, currency: currency)}$suffix';
    return HazinaPrivacyBlur(
      blurred: blurred,
      child: Text(
        formatted,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}
