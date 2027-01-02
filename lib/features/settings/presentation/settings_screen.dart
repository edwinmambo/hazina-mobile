import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/reports/hazina_pdf_service.dart';
import 'package:flutter_starter/features/security/app_lock_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/settings/presentation/theme_controller.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Clean, consumer-friendly Profile & Preferences screen:
/// - Familiar profile header with avatar, phone, email, and active Chama badge
/// - Account-tied preferences (Privacy Blur, Preferred Contact Channel, Biometric / Quick PIN)
/// - 1-Tap Member Passbook PDF export
/// - App/Device-tied preferences (Theme Mode)
/// - Any member can start a brand-new Chama (becoming its Chairman)
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openSetup(BuildContext context, {String? groupId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openSetPinDialog(BuildContext context, WidgetRef ref) async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final canBio = await ref.read(appLockControllerProvider.notifier).canCheckBiometrics();
    if (!context.mounted) return;
    var enableBio = canBio;

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) => AlertDialog(
            title: const Text('Set 4-Digit Quick PIN'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: pinCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '4-Digit PIN',
                    hintText: '••••',
                    counterText: '',
                  ),
                ),
                const Gap(10),
                TextField(
                  controller: confirmCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm 4-Digit PIN',
                    hintText: '••••',
                    counterText: '',
                  ),
                ),
                if (canBio) ...[
                  const Gap(8),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Also unlock with Fingerprint / Face ID'),
                    value: enableBio,
                    onChanged: (v) => setDlgState(() => enableBio = v),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(dlgCtx).pop(), child: const Text('Cancel')),
              FilledButton(
                onPressed: () async {
                  final p1 = pinCtrl.text.trim();
                  final p2 = confirmCtrl.text.trim();
                  if (!RegExp(r'^\d{4}$').hasMatch(p1) || p1 != p2) {
                    HazinaIslandNotification.show(
                      context,
                      title: 'Enter matching 4-digit PINs',
                      isError: true,
                    );
                    return;
                  }
                  await ref
                      .read(appLockControllerProvider.notifier)
                      .enableWithPin(p1, useBiometrics: enableBio);
                  if (!dlgCtx.mounted) return;
                  Navigator.of(dlgCtx).pop();
                  if (!context.mounted) return;
                  HazinaIslandNotification.show(
                    context,
                    title: 'Quick PIN & Biometric Lock Enabled',
                    subtitle: 'Balances stay protected when you leave Hazina',
                    icon: Icons.lock_outline_rounded,
                  );
                },
                child: const Text('Enable Lock'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final blurred = ref.watch(privacyBlurControllerProvider);
    final lockState = ref.watch(appLockControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final preferredChannel = auth.user?.preferredChannel ?? 'WHATSAPP';

    final summary = active != null
        ? ref.watch(activeMemberSummaryProvider(active.groupId)).value
        : null;
    final contributions = active != null
        ? (ref.watch(groupContributionsStreamProvider(active.groupId)).value ??
              const <ContributionItem>[])
        : const <ContributionItem>[];
    final myFullName = (auth.user?.fullName ?? '').trim().toLowerCase();
    final myContributions = contributions
        .where(
          (c) =>
              c.id.startsWith('local-') ||
              (myFullName.isNotEmpty && c.memberName.trim().toLowerCase() == myFullName),
        )
        .toList();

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

        // 2. Member Passbook PDF Export
        if (active != null && auth.user != null) ...[
          HazinaFadeSlide(
            index: 1,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: const Text(
                    'Download My Passbook (PDF)',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    'Shareable contribution & standing statement for ${active.groupName}',
                  ),
                  trailing: const Icon(Icons.ios_share_rounded),
                  onTap: () => unawaited(
                    HazinaPdfService.shareMemberPassbookPdf(
                      user: auth.user!,
                      membership: active,
                      summary: summary,
                      myContributions: myContributions,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Gap(18),
        ],

        // 3. Account Privacy, Security & Contact Preferences (Tied to Signed-In User)
        HazinaFadeSlide(
          index: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Privacy & Security',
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
                  Divider(height: 18, color: colorScheme.outlineVariant),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Biometric / 4-Digit Quick PIN Lock',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      lockState.enabled
                          ? 'Active — unlocks via Fingerprint, Face ID, or your 4-digit PIN'
                          : 'Protect balances when handing your phone to someone else',
                    ),
                    value: lockState.enabled,
                    onChanged: (next) {
                      if (next) {
                        unawaited(_openSetPinDialog(context, ref));
                      } else {
                        unawaited(ref.read(appLockControllerProvider.notifier).disableLock());
                        HazinaIslandNotification.show(context, title: 'Quick PIN Lock disabled');
                      }
                    },
                  ),
                  if (lockState.enabled)
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Use Fingerprint / Face ID',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                      value: lockState.biometricEnabled,
                      onChanged: (v) => unawaited(
                        ref.read(appLockControllerProvider.notifier).setBiometricPreference(v),
                      ),
                    ),
                  Divider(height: 22, color: colorScheme.outlineVariant),
                  Text(
                    'Preferred Contact Channel',
                    style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(4),
                  Text(
                    'How Chama officials should send your reminders & updates.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'WHATSAPP',
                          icon: Icon(Icons.chat_rounded, size: 17),
                          label: Text('WhatsApp'),
                        ),
                        ButtonSegment(
                          value: 'SMS',
                          icon: Icon(Icons.sms_outlined, size: 17),
                          label: Text('SMS'),
                        ),
                      ],
                      selected: {preferredChannel},
                      onSelectionChanged: (sel) async {
                        final ok = await ref
                            .read(authControllerProvider.notifier)
                            .updatePreferredChannel(sel.first);
                        if (!context.mounted) return;
                        if (ok) {
                          HazinaIslandNotification.show(
                            context,
                            title: 'Contact channel updated',
                            subtitle: 'Reminders set to ${sel.first == 'SMS' ? 'SMS' : 'WhatsApp'}',
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(18),

        // 4. App Display Preferences (Carried Over on This Phone)
        HazinaFadeSlide(
          index: 3,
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

        // 5. Start a New Chama Shortcut (Available to ANY Member — becomes Chair of the new Chama)
        const Gap(18),
        HazinaFadeSlide(
          index: 4,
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
                  'Start a New Chama',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text('Create your own Chama with custom pots, rules, and roles'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(_openSetup(context)),
              ),
            ),
          ),
        ),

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
        const Gap(18),
        Center(
          child: Text(
            'Hazina v1.7.0 · Server: ${Uri.tryParse(resolveApiBaseUrl(ref.watch(sharedPreferencesProvider).getString(TokenStorageKeys.customApiUrl)))?.host ?? 'local'}',
            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
