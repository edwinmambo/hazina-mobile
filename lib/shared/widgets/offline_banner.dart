import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:material_ui/material_ui.dart';

class OfflineBanner extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onlineAsync = ref.watch(isOnlineProvider);
    final isOffline = onlineAsync.value == false;
    final simulated = ref.watch(simulatedOfflineProvider);
    final pendingOps = ref.watch(pendingSyncOpsStreamProvider).value ?? const [];

    if (!isOffline && pendingOps.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isOffline ? colorScheme.errorContainer : colorScheme.tertiaryContainer;
    final fgColor = isOffline ? colorScheme.onErrorContainer : colorScheme.onTertiaryContainer;

    final message = isOffline
        ? 'Offline mode${pendingOps.isNotEmpty ? ' · ${pendingOps.length} item(s) queued' : ' · showing SQLite cache'}'
        : '${pendingOps.length} offline item(s) ready to sync';

    return Material(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(
              isOffline ? Icons.cloud_off_rounded : Icons.cloud_upload_outlined,
              size: 18,
              color: fgColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: fgColor, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            if (simulated)
              TextButton(
                onPressed: () {
                  ref.read(simulatedOfflineProvider.notifier).disableOfflineSimulation();
                },
                child: Text('Go Online', style: TextStyle(color: fgColor)),
              )
            else if (!isOffline && pendingOps.isNotEmpty)
              TextButton(
                onPressed: () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
                child: Text('Sync Now', style: TextStyle(color: fgColor)),
              ),
          ],
        ),
      ),
    );
  }
}
