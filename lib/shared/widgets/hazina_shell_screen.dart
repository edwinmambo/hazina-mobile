import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/features/actions/presentation/quick_actions_screen.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/home/presentation/home_screen.dart';
import 'package:flutter_starter/features/meetings/presentation/meetings_screen.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/settings_screen.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/offline_banner.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class HazinaShellScreen extends ConsumerStatefulWidget {
  const new({this.initialTab = 0, super.key});

  final int initialTab;

  @override
  ConsumerState<HazinaShellScreen> createState() => _HazinaShellScreenState();
}

class _HazinaShellScreenState extends ConsumerState<HazinaShellScreen> {
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    });
  }

  Future<void> _openSetup({String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openGroupSwitcher() async {
    final auth = ref.read(authControllerProvider);
    final canCreateChama = auth.memberships.isEmpty || (auth.activeMembership?.isChair ?? false);
    final codeCtrl = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    canCreateChama ? 'Switch or Create Chama' : 'Switch or Join Chama',
                    style: Theme.of(sheetCtx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (canCreateChama)
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        unawaited(_openSetup());
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Chama'),
                    ),
                ],
              ),
              const Gap(12),
              for (final m in auth.memberships)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.surfaceContainerHigh,
                    child: Icon(Icons.groups_rounded, color: colorScheme.primary),
                  ),
                  title: Text(m.groupName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${m.displayRole} · ${m.enableLoans ? 'Loans enabled' : 'Savings only'} · ${m.inviteCode}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: m.groupId == auth.activeMembership?.groupId
                      ? Icon(Icons.check_circle_rounded, color: colorScheme.primary)
                      : null,
                  onTap: () {
                    unawaited(ref.read(authControllerProvider.notifier).selectGroup(m.groupId));
                    Navigator.of(sheetCtx).pop();
                  },
                ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Join with Invite Code',
                        hintText: 'Enter code',
                        isDense: true,
                      ),
                    ),
                  ),
                  const Gap(8),
                  OutlinedButton(
                    onPressed: () async {
                      final ok = await ref
                          .read(authControllerProvider.notifier)
                          .joinGroupByCode(codeCtrl.text);
                      if (!sheetCtx.mounted) return;
                      Navigator.of(sheetCtx).pop();
                      if (ok) {
                        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
                      }
                    },
                    child: const Text('Join'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final blurred = ref.watch(privacyBlurControllerProvider);
    final syncState = ref.watch(syncControllerProvider);
    final outbox = ref.watch(pendingSyncOpsStreamProvider).value ?? const [];
    final isOffline = ref.watch(isOnlineProvider).value == false;
    final colorScheme = Theme.of(context).colorScheme;

    final syncPillStatus = outbox.any((o) => o.status == 'failed')
        ? 'failed'
        : (outbox.isNotEmpty ? 'pending' : (isOffline ? 'offline' : 'synced'));

    final pages = [
      HomeScreen(onJumpToContribute: () => setState(() => _tabIndex = 1)),
      const QuickActionsScreen(),
      const MeetingsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
        title: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => unawaited(_openGroupSwitcher()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        active?.groupName ?? 'Hazina',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        (active?.displayRole ?? 'TAP TO START').toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more_rounded, size: 20, color: colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        actions: [
          // Stitch chip-with-icon: Synced / Pending / Offline pill
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: syncState.isSyncing
                ? null
                : () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
            child: SyncStatusBadge(status: syncPillStatus),
          ),
          const SizedBox(width: 8),
          if (active != null && active.isChair) ...[
            _CircularHeaderIconButton(
              tooltip: 'Chama Setup & Rules',
              icon: Icons.tune_rounded,
              onPressed: () => unawaited(_openSetup(groupId: active.groupId)),
            ),
            const SizedBox(width: 8),
          ],
          // Stitch button-icon: 40x40 circular bordered Privacy Blur button
          _CircularHeaderIconButton(
            tooltip: blurred ? 'Reveal balances' : 'Privacy blur balances',
            icon: blurred ? Icons.visibility_off_rounded : Icons.visibility_outlined,
            onPressed: () => unawaited(ref.read(privacyBlurControllerProvider.notifier).toggle()),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              switchInCurve: Curves.easeOutCubic,
              child: KeyedSubtree(key: ValueKey<int>(_tabIndex), child: pages[_tabIndex]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments_rounded),
              label: 'Actions',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_2_outlined),
              selectedIcon: Icon(Icons.groups_2_rounded),
              label: 'Meetings',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularHeaderIconButton extends StatelessWidget {
  const new({required this.tooltip, required this.icon, required this.onPressed});

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: CircleBorder(side: BorderSide(color: colorScheme.outlineVariant)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 19, color: colorScheme.onSurface),
          ),
        ),
      ),
    );
  }
}
