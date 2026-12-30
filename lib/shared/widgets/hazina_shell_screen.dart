import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/features/actions/presentation/quick_actions_screen.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/chair/presentation/chair_management_screen.dart';
import 'package:flutter_starter/features/home/presentation/home_screen.dart';
import 'package:flutter_starter/features/meetings/presentation/meetings_screen.dart';
import 'package:flutter_starter/features/settings/presentation/settings_screen.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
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
    final canCreateChama = auth.memberships.isEmpty || (auth.activeMembership?.isChair ?? false);
    final codeCtrl = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 26;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    canCreateChama ? 'Your Chamas' : 'Switch or Join Chama',
                    style: Theme.of(sheetCtx).textTheme.titleLarge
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
              const Gap(14),
              for (final m in auth.memberships)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 2),
                  leading: CircleAvatar(
                    backgroundColor: m.groupId == auth.activeMembership?.groupId
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerHigh,
                    child: Icon(
                      Icons.groups_rounded,
                      color: m.groupId == auth.activeMembership?.groupId
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(m.groupName, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    '${m.displayRole} · ${m.enableLoans ? 'Loans enabled' : 'Savings only'} · ${m.inviteCode}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: m.groupId == auth.activeMembership?.groupId
                      ? Icon(Icons.check_circle_rounded, color: colorScheme.primary)
                      : null,
                  onTap: () {
                    final wasDifferent = m.groupId != auth.activeMembership?.groupId;
                    unawaited(ref.read(authControllerProvider.notifier).selectGroup(m.groupId));
                    Navigator.of(sheetCtx).pop();
                    if (wasDifferent && mounted) {
                      HazinaIslandNotification.show(
                        context,
                        title: 'Switched to ${m.groupName}',
                        subtitle: 'Viewing as ${m.displayRole}',
                        icon: Icons.swap_horiz_rounded,
                      );
                    }
                  },
                ),
              const Divider(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Join with Invite Code',
                        hintText: 'e.g. HZN-COUSINS',
                      ),
                    ),
                  ),
                  const Gap(10),
                  OutlinedButton(
                    onPressed: () async {
                      final code = codeCtrl.text.trim();
                      if (code.isEmpty) return;
                      final ok = await ref
                          .read(authControllerProvider.notifier)
                          .joinGroupByCode(code);
                      if (!sheetCtx.mounted) return;
                      Navigator.of(sheetCtx).pop();
                      if (!mounted) return;
                      if (ok) {
                        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
                        HazinaIslandNotification.show(
                          context,
                          title: 'Joined Chama!',
                          subtitle: 'Invite code $code linked to your account',
                        );
                      } else {
                        HazinaIslandNotification.show(
                          context,
                          title: 'Invite code not found',
                          subtitle: 'Double-check the code with your Chairman',
                          isError: true,
                        );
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
    final syncState = ref.watch(syncControllerProvider);
    final outbox = ref.watch(pendingSyncOpsStreamProvider).value ?? const [];
    final colorScheme = Theme.of(context).colorScheme;
    final isChair = active?.isChair ?? false;

    final pages = <Widget>[
      HomeScreen(onJumpToContribute: () => setState(() => _tabIndex = 1)),
      const QuickActionsScreen(),
      const MeetingsScreen(),
      if (isChair) const ChairManagementScreen(),
      const SettingsScreen(),
    ];

    final profileTabIndex = pages.length - 1;
    final safeIndex = _tabIndex.clamp(0, profileTabIndex);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
        title: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => unawaited(_openGroupSwitcher()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HazinaLogoMark(size: 36),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        active?.groupName ?? 'Hazina',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        (active?.displayRole ?? 'TAP TO START').toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: colorScheme.primary,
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
          // Only show a sync pill if there are unsynced local changes waiting to send!
          if (outbox.isNotEmpty) ...[
            ActionChip(
              avatar: SizedBox(
                width: 14,
                height: 14,
                child: syncState.isSyncing
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : Icon(Icons.cloud_upload_outlined, size: 15, color: colorScheme.primary),
              ),
              label: Text(
                syncState.isSyncing ? 'Sending...' : '${outbox.length} queued',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
              onPressed: syncState.isSyncing
                  ? null
                  : () => unawaited(ref.read(syncControllerProvider.notifier).syncNow()),
            ),
            const SizedBox(width: 8),
          ],
          HazinaUserAvatar(
            fullName: auth.user?.fullName ?? 'Hazina',
            isSelected: safeIndex == profileTabIndex,
            onTap: () => setState(() => _tabIndex = profileTabIndex),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0.02, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<String>('${active?.groupId ?? 'none'}_$safeIndex'),
                child: pages[safeIndex],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).navigationBarTheme.backgroundColor,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.payments_outlined),
                selectedIcon: Icon(Icons.payments_rounded),
                label: 'Contribute',
              ),
              const NavigationDestination(
                icon: Icon(Icons.groups_2_outlined),
                selectedIcon: Icon(Icons.groups_2_rounded),
                label: 'Meetings',
              ),
              if (isChair)
                const NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                  label: 'Chair',
                ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
