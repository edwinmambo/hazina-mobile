import 'package:flutter_starter/app/theme/app_theme.dart';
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
        AppTheme.warningContainer,
        AppTheme.onWarningContainer,
      ),
      'failed' => (
        'Failed',
        Icons.error_outline_rounded,
        const Color(0xFFFFDAD6),
        const Color(0xFF93000A),
      ),
      'offline' => (
        'Offline',
        Icons.cloud_off_rounded,
        AppTheme.warningContainer,
        AppTheme.onWarningContainer,
      ),
      _ => (
        'Synced',
        Icons.cloud_done_outlined,
        AppTheme.successContainer,
        AppTheme.onSuccessContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
