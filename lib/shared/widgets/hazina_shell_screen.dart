import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/features/actions/presentation/quick_actions_screen.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/home/presentation/home_screen.dart';
import 'package:flutter_starter/features/meetings/presentation/meetings_screen.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/settings_screen.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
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

  Future<void> _openSetup({String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openGroupSwitcher() async {
    final auth = ref.read(authControllerProvider);
    final codeCtrl = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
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
                    'Your Chamas',
                    style: Theme.of(sheetCtx).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      unawaited(_openSetup());
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New Chama'),
                  ),
                ],
              ),
              const Gap(10),
              for (final m in auth.memberships)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(Icons.groups_rounded, color: colorScheme.onPrimaryContainer),
                  ),
                  title: Text(m.groupName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${m.displayRole} · ${m.enableLoans ? 'Loans ON' : 'Merry-Go-Round / Savings'} · ${m.inviteCode}',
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
                        hintText: 'HZN-COUSINS',
                        isDense: true,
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
          borderRadius: BorderRadius.circular(10),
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
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${active?.displayRole ?? 'Set Up or Join'} · Tap to switch',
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
          if (active != null && active.isChair)
            IconButton(
              tooltip: 'Chama Setup & Rules',
              onPressed: () => unawaited(_openSetup(groupId: active.groupId)),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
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
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
