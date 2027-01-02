import 'dart:async';

import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Signature Mercury-styled Hazina geometric orbital diamond emblem.
class HazinaLogoMark extends StatelessWidget {
  const new({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.mercuryNight, Color(0xFF28253B)],
        ),
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(color: AppTheme.mercuryPeriwinkle.withValues(alpha: 0.45), width: 1.1),
      ),
      child: CustomPaint(painter: _HazinaEmblemPainter()),
    );
  }
}

class _HazinaEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.28;

    final haloPaint = Paint()
      ..color = AppTheme.mercuryPeriwinkle.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;

    final indigoStroke = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppTheme.mercuryPeriwinkle, AppTheme.mercuryIndigo],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.068
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final nodeFill = Paint()
      ..color = AppTheme.mercuryCanvas
      ..style = PaintingStyle.fill;

    final diamond = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r, cy)
      ..close();
    canvas
      ..drawCircle(Offset(cx, cy), r * 1.18, haloPaint)
      ..drawPath(diamond, indigoStroke)
      ..drawCircle(Offset(cx, cy), size.width * 0.095, nodeFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Familiar top-right circular user initials avatar (taps straight to Profile).
class HazinaUserAvatar extends StatelessWidget {
  const new({
    required this.fullName,
    this.onTap,
    this.size = 38,
    this.isSelected = false,
    super.key,
  });

  final String fullName;
  final VoidCallback? onTap;
  final double size;
  final bool isSelected;

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'H';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Profile & Settings ($fullName)',
      child: Material(
        color: isSelected ? colorScheme.primary : colorScheme.primaryContainer,
        shape: CircleBorder(
          side: BorderSide(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: 1.4,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(
                _initials(fullName),
                style: TextStyle(
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? colorScheme.onPrimary : colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dynamic-Island-style themed floating notification pill at the top of the screen.
abstract final class HazinaIslandNotification {
  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context, {
    required String title,
    String? subtitle,
    IconData? icon,
    bool isError = false,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(subtitle != null ? '$title · $subtitle' : title)));
      return;
    }

    _dismissCurrent();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _IslandOverlayPill(
        title: title,
        subtitle: subtitle,
        icon: icon ?? (isError ? Icons.error_outline_rounded : Icons.check_circle_rounded),
        isError: isError,
        onDismiss: _dismissCurrent,
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(const Duration(milliseconds: 2800), _dismissCurrent);
  }

  static void _dismissCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}

class _IslandOverlayPill extends StatefulWidget {
  const new({
    required this.title,
    required this.icon,
    required this.isError,
    required this.onDismiss,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  State<_IslandOverlayPill> createState() => _IslandOverlayPillState();
}

class _IslandOverlayPillState extends State<_IslandOverlayPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bgColor = widget.isError ? const Color(0xFF581D27) : AppTheme.mercuryNight;
    final accentColor = widget.isError ? const Color(0xFFFFA8B2) : AppTheme.mercuryPeriwinkle;
    final borderColor = widget.isError
        ? const Color(0xFF9C404E)
        : AppTheme.mercuryIndigo.withValues(alpha: 0.7);

    return Positioned(
      top: topInset + 10,
      left: 20,
      right: 20,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: SlideTransition(
            position: _slide,
            child: ScaleTransition(
              scale: _scale,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: widget.onDismiss,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: borderColor, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.24),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(widget.icon, size: 17, color: accentColor),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                                Text(
                                  widget.subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFE6C9C0),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
