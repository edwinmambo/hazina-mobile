import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/settings/presentation/privacy_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:flutter_starter/shared/widgets/hazina_privacy_text.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated Chairman Management Tab — clean, spacious governance center to:
/// 1. Edit Chama name, motto, loan settings, and contribution pots
/// 2. Share invite link / invite code
/// 3. Add members, assign segregated roles, or remove members from the Chama
class ChairManagementScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ChairManagementScreen> createState() => _ChairManagementScreenState();
}

class _ChairManagementScreenState extends ConsumerState<ChairManagementScreen> {
  bool _busy = false;

  static const _roleChoices = [
    ('Member', 'MEMBER', false),
    ('Chair', 'CHAIR', false),
    ('Assistant Chair', 'CHAIR', true),
    ('Treasurer', 'TREASURER', false),
    ('Secretary', 'SECRETARY', false),
    ('Assistant Secretary', 'SECRETARY', true),
  ];

  void _toast(String title, {String? subtitle, bool isError = false}) {
    if (!mounted) return;
    HazinaIslandNotification.show(context, title: title, subtitle: subtitle, isError: isError);
  }

  Future<void> _openEditChamaScreen(String groupId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openAddMemberSheet(MobileMembership active) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var selectedLabel = 'Member';
    final colorScheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad =
            MediaQuery.viewInsetsOf(sheetCtx).bottom + MediaQuery.paddingOf(sheetCtx).bottom + 24;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 6, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Member to ${active.groupName}',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Their account links automatically when they sign in with this phone number.',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(16),
                  TextField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g. Faith Njeri',
                    ),
                  ),
                  const Gap(12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.call_outlined),
                      labelText: 'Kenyan Phone Number',
                      hintText: '0712 345 678',
                    ),
                  ),
                  const Gap(12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedLabel,
                    decoration: const InputDecoration(labelText: 'Assign Role'),
                    items: [
                      for (final (label, _, _) in _roleChoices)
                        DropdownMenuItem(value: label, child: Text(label)),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedLabel = val);
                    },
                  ),
                  const Gap(20),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final phone = phoneCtrl.text.trim();
                        if (phone.replaceAll(RegExp(r'\D'), '').length < 9) {
                          _toast('Enter a valid Kenyan phone number', isError: true);
                          return;
                        }
                        final choice = _roleChoices.firstWhere((c) => c.$1 == selectedLabel);
                        final fullName = nameCtrl.text.trim().length >= 2
                            ? nameCtrl.text.trim()
                            : 'Member ${phone.substring(phone.length - 4)}';
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(chamaSetupRepositoryProvider)
                              .manualAddMember(
                                groupId: active.groupId,
                                member: DraftMemberInput(
                                  fullName: fullName,
                                  phone: phone,
                                  role: choice.$2,
                                  isAssistant: choice.$3,
                                ),
                              );
                          _toast('Added $fullName', subtitle: 'Role: ${choice.$1}');
                        } on Object catch (e) {
                          _toast(
                            ChamaSetupRepository.extractError(e, 'Could not add member'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Add Member'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openMemberActionsSheet(MobileMembership active, MemberItem member) async {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelf = member.id == active.membershipId;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colorScheme.surface,
      builder: (sheetCtx) {
        final bottomPad = MediaQuery.paddingOf(sheetCtx).bottom + 24;
        return Padding(
          padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.fullName,
                style: Theme.of(sheetCtx).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${member.phone} · Current role: ${member.role}',
                style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
              ),
              const Gap(16),
              Text(
                'Assign Chama Role',
                style: Theme.of(sheetCtx).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, roleCode, isAsst) in _roleChoices)
                    ActionChip(
                      label: Text(label),
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(chamaSetupRepositoryProvider)
                              .updateMemberRole(
                                groupId: active.groupId,
                                membershipId: member.id,
                                role: roleCode,
                                isAssistant: isAsst,
                              );
                          _toast('Role updated', subtitle: '${member.fullName} → $label');
                        } on Object catch (e) {
                          _toast(
                            ChamaSetupRepository.extractError(e, 'Could not change role'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                    ),
                ],
              ),
              if (!isSelf) ...[
                const Gap(18),
                Divider(color: colorScheme.outlineVariant),
                const Gap(14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      side: BorderSide(color: colorScheme.error),
                    ),
                    onPressed: () async {
                      Navigator.of(sheetCtx).pop();
                      await _confirmRemoveMember(active, member);
                    },
                    icon: const Icon(Icons.person_remove_outlined),
                    label: Text('Remove ${member.fullName.split(' ').first} from Chama'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmRemoveMember(MobileMembership active, MemberItem member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text('Remove ${member.fullName}?'),
        content: const Text(
          'This removes them from active Chama pots and future unpaid rotational turns. Their historical ledger entries remain preserved.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dlgCtx).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dlgCtx).colorScheme.error,
              foregroundColor: Theme.of(dlgCtx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dlgCtx).pop(true),
            child: const Text('Remove Member'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .removeMember(groupId: active.groupId, membershipId: member.id);
      _toast('Removed ${member.fullName}', subtitle: 'Future turns rebalanced');
    } on Object catch (e) {
      _toast(ChamaSetupRepository.extractError(e, 'Could not remove member'), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    final blurred = ref.watch(privacyBlurControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    if (active == null || !active.isChair) {
      return const Center(child: Text('Chairman permissions required.'));
    }

    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];
    final rules = ref.watch(groupRulesStreamProvider(active.groupId)).value ?? const [];

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 18, 18, bottomSafe + 32),
      children: [
        // 1. Chama Governance & Details Card
        HazinaFadeSlide(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              active.groupName,
                              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${members.length} members · ${rules.length} active pot(s) · '
                              '${active.enableLoans ? 'Loans enabled' : 'Savings only'}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Member Invite Code',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                active.inviteCode,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.primary,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    'Join "${active.groupName}" on Hazina! Invite Code: ${active.inviteCode}',
                              ),
                            );
                            _toast('Invite code copied!', subtitle: active.inviteCode);
                          },
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy Invite'),
                        ),
                      ],
                    ),
                  ),
                  const Gap(16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: () => unawaited(_openEditChamaScreen(active.groupId)),
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Edit Chama Details, Loans & Pots'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(24),

        // 2. Members & Roles Roster
        HazinaFadeSlide(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Chama Members (${members.length})',
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _busy ? null : () => unawaited(_openAddMemberSheet(active)),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('Add Member'),
                  ),
                ],
              ),
              const Gap(6),
              Text(
                'Tap any member to change their role or remove them from this Chama.',
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const Gap(12),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < members.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
                      InkWell(
                        onTap: _busy
                            ? null
                            : () => unawaited(_openMemberActionsSheet(active, members[i])),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              HazinaUserAvatar(fullName: members[i].fullName, size: 40),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      members[i].fullName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${members[i].role} · ${members[i].phone}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  HazinaMoneyText(
                                    amount: members[i].savings,
                                    currency: active.currency,
                                    blurred: blurred,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Manage',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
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
      ],
    );
  }
}
