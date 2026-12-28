import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/theme_controller.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final blurred = ref.watch(privacyBlurControllerProvider);
    final simulatedOffline = ref.watch(simulatedOfflineProvider);
    final syncState = ref.watch(syncControllerProvider);
    final outbox = ref.watch(pendingSyncOpsStreamProvider).value ?? const [];
    final auth = ref.watch(authControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance & Privacy',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Gap(12),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('System')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    unawaited(
                      ref.read(themeModeControllerProvider.notifier).setThemeMode(selection.first),
                    );
                  },
                ),
                const Gap(10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Privacy Blur Balances'),
                  subtitle: const Text('Mask KES savings & loan figures in public spaces'),
                  value: blurred,
                  onChanged: (_) =>
                      unawaited(ref.read(privacyBlurControllerProvider.notifier).toggle()),
                ),
              ],
            ),
          ),
        ),
        const Gap(14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Offline Sync Engine (Drift Outbox)',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    SyncStatusBadge(
                      status: outbox.any((o) => o.status == 'failed')
                          ? 'failed'
                          : (outbox.isNotEmpty ? 'pending' : 'synced'),
                    ),
                  ],
                ),
                const Gap(6),
                Text(
                  syncState.lastMessage ?? 'Queued mutations carry UUID v4 idempotency keys.',
                  style: textTheme.bodySmall,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Simulate Offline Mode'),
                  subtitle: const Text('Test queueing offline contributions & attendance'),
                  value: simulatedOffline,
                  onChanged: (val) {
                    final notifier = ref.read(simulatedOfflineProvider.notifier);
                    if (val) {
                      notifier.enableOfflineSimulation();
                    } else {
                      notifier.disableOfflineSimulation();
                    }
                  },
                ),
                if (outbox.isNotEmpty) ...[
                  const Divider(),
                  for (final op in outbox)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${op.entityType} (${op.httpMethod})'),
                      subtitle: Text(
                        'Key: ${op.idempotencyKey.substring(0, 12)}…'
                        '${op.lastError != null ? '\nError: ${op.lastError}' : ''}',
                      ),
                      trailing: SyncStatusBadge(status: op.status),
                    ),
                ],
                const Gap(8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: syncState.isSyncing
                        ? null
                        : () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
                    icon: const Icon(Icons.sync_rounded),
                    label: Text(
                      syncState.isSyncing
                          ? 'Syncing...'
                          : 'Manual Sync Now (${outbox.length} queued)',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text(auth.user?.fullName ?? 'Hazina User'),
            subtitle: Text('${auth.user?.phone ?? ''} · ${auth.user?.email ?? ''}'),
            trailing: OutlinedButton(
              onPressed: () => unawaited(ref.read(authControllerProvider.notifier).logout()),
              child: const Text('Sign Out'),
            ),
          ),
        ),
      ],
    );
  }
}
