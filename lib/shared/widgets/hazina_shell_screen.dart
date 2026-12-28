import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/features/actions/presentation/quick_actions_screen.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/home/presentation/home_screen.dart';
import 'package:flutter_starter/features/meetings/presentation/meetings_screen.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/settings_screen.dart';
import 'package:flutter_starter/shared/widgets/offline_banner.dart';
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

  Future<void> _openGroupSwitcher() async {
    final auth = ref.read(authControllerProvider);
    final codeCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Switch or Join Chama',
                style: Theme.of(sheetCtx).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(12),
              for (final m in auth.memberships)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.groups_rounded),
                  title: Text(m.groupName),
                  subtitle: Text('${m.role} · Invite: ${m.inviteCode}'),
                  trailing: m.groupId == auth.activeMembership?.groupId
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0F766E))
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
                        hintText: 'HZN-TWENDE',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const Gap(8),
                  FilledButton(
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

    final pages = [
      const HomeScreen(),
      const QuickActionsScreen(),
      const MeetingsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => unawaited(_openGroupSwitcher()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active?.groupName ?? 'Hazina Chama',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${active?.role ?? 'MEMBER'} · Tap to switch',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more_rounded, size: 18),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: blurred ? 'Reveal balances' : 'Privacy blur balances',
            onPressed: () => unawaited(ref.read(privacyBlurControllerProvider.notifier).toggle()),
            icon: Icon(blurred ? Icons.visibility_off_rounded : Icons.visibility_outlined),
          ),
          IconButton(
            tooltip: 'Sync with Hazina Ledger',
            onPressed: syncState.isSyncing
                ? null
                : () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
            icon: Icon(syncState.isSyncing ? Icons.sync_rounded : Icons.cloud_done_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: pages[_tabIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Actions',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Meetings',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
