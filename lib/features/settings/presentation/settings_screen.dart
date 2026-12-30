import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/theme_controller.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Clean, consumer-friendly Profile & Preferences screen:
/// - Familiar profile header with avatar, phone, email, and active Chama badge
/// - Clear separation between Account-tied preferences (Privacy Blur) and
///   App/Device-tied preferences (Theme Mode)
/// - Zero developer/debug clutter (Offline simulation removed)
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openSetup(BuildContext context, {String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final blurred = ref.watch(privacyBlurControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final canManageOrCreateChama = auth.memberships.isEmpty || (active?.isChair ?? false);

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 32),
      children: [
        // 1. Familiar Profile Card
        HazinaFadeSlide(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  HazinaUserAvatar(fullName: auth.user?.fullName ?? 'Hazina User', size: 56),
                  const Gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.user?.fullName ?? 'Hazina Member',
                          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth.user?.phone ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if ((auth.user?.email ?? '').isNotEmpty)
                          Text(
                            auth.user!.email,
                            style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                          ),
                        if (active != null) ...[
                          const Gap(8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${active.groupName} · ${active.displayRole}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(18),

        // 2. Account Preferences (Tied to Signed-In User)
        HazinaFadeSlide(
          index: 1,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Privacy',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Tied to your account — remembered whenever you sign in.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Blur Balances on Screen',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Softly blurs KES amounts in public spaces (tap eye on Home anytime)',
                    ),
                    value: blurred,
                    onChanged: (_) =>
                        unawaited(ref.read(privacyBlurControllerProvider.notifier).toggle()),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(18),

        // 3. App Display Preferences (Carried Over on This Phone)
        HazinaFadeSlide(
          index: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App Appearance',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Saved to this device across accounts.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(14),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                        ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) {
                        unawaited(
                          ref
                              .read(themeModeControllerProvider.notifier)
                              .setThemeMode(selection.first),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 4. Chair Chama Creation Shortcut (Only for Chair / New Founders)
        if (canManageOrCreateChama) ...[
          const Gap(18),
          HazinaFadeSlide(
            index: 3,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(Icons.group_add_rounded, color: colorScheme.onPrimaryContainer),
                  ),
                  title: const Text(
                    'Start Another Chama',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Create a new group with its own rules and members'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => unawaited(_openSetup(context)),
                ),
              ),
            ),
          ),
        ],

        const Gap(24),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
            onPressed: () => unawaited(ref.read(authControllerProvider.notifier).logout()),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
        ),
      ],
    );
  }
}
