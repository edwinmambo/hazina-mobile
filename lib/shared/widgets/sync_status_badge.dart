import 'package:material_ui/material_ui.dart';

class SyncStatusBadge extends StatelessWidget {
  const new({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, bg, fg) = switch (status.toLowerCase()) {
      'pending' => (
        'Pending',
        Icons.schedule_rounded,
        const Color(0xFFFEF3C7),
        const Color(0xFF92400E),
      ),
      'failed' => (
        'Failed',
        Icons.error_outline_rounded,
        const Color(0xFFFEE2E2),
        const Color(0xFF991B1B),
      ),
      _ => (
        'Synced',
        Icons.check_circle_outline_rounded,
        const Color(0xFFD1FAE5),
        const Color(0xFF065F46),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
