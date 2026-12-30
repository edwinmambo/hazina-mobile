import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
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
/// 1. Edit Chama details, M-Pesa collection point, loan settings, and contribution pots
/// 2. Share invite links directly via the Chairman's own WhatsApp (`wa.me`)
/// 3. Create Custom Roles with tailored permissions (e.g. "Group Leader" = Finance + Meetings)
/// 4. Add members, assign multiple roles / custom roles, send personal WhatsApp invites, or remove members
class ChairManagementScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ChairManagementScreen> createState() => _ChairManagementScreenState();
}

class _ChairManagementScreenState extends ConsumerState<ChairManagementScreen> {
  bool _busy = false;
  String? _loadedGroupId;
  List<Map<String, dynamic>> _customRoles = const [];

  static const _roleChoices = [
    ('Member', 'MEMBER', false),
    ('Chair', 'CHAIR', false),
    ('Assistant Chair', 'CHAIR', true),
    ('Treasurer', 'TREASURER', false),
    ('Secretary', 'SECRETARY', false),
    ('Assistant Secretary', 'SECRETARY', true),
  ];

  static const _extraRoleOptions = [
    ('CHAIR', 'Chair'),
    ('TREASURER', 'Treasurer'),
    ('SECRETARY', 'Secretary'),
  ];

  static const _permissionOptions = [
    ('MANAGE_CHAMA', 'Edit Chama & Rules'),
    ('MANAGE_MEMBERS', 'Add / Manage Members'),
    ('MANAGE_FINANCES', 'Treasurer / Finances'),
    ('RECORD_MEETINGS', 'Secretary / Meetings'),
  ];

  void _toast(String title, {String? subtitle, bool isError = false}) {
    if (!mounted) return;
    HazinaIslandNotification.show(context, title: title, subtitle: subtitle, isError: isError);
  }

  Future<void> _loadCustomRoles(String groupId) async {
    try {
      final list = await ref.read(chamaSetupRepositoryProvider).listCustomRoles(groupId);
      if (!mounted) return;
      setState(() => _customRoles = list);
    } on Object {
      // Offline or unavailable: retain existing list
    }
  }

  Future<void> _openEditChamaScreen(String groupId) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ChamaOnboardingSettingsScreen(groupId: groupId)),
    );
  }

  Future<void> _openCreateCustomRoleSheet(MobileMembership active) async {
    final nameCtrl = TextEditingController();
    final selectedPerms = <String>{'MANAGE_FINANCES', 'RECORD_MEETINGS'};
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
                    'Create Custom Role',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'Combine permissions for small groups (e.g. "Leader" with Treasurer + Secretary access).',
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(16),
                  TextField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Role Name',
                      hintText: 'e.g. Group Leader or Assistant Treasurer',
                    ),
                  ),
                  const Gap(14),
                  Text(
                    'Allowed Capabilities',
                    style: Theme.of(ctx).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(6),
                  for (final (code, label) in _permissionOptions)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      value: selectedPerms.contains(code),
                      onChanged: (checked) {
                        setModalState(() {
                          if (checked ?? false) {
                            selectedPerms.add(code);
                          } else {
                            selectedPerms.remove(code);
                          }
                        });
                      },
                    ),
                  const Gap(16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final roleName = nameCtrl.text.trim();
                        if (roleName.length < 2 || selectedPerms.isEmpty) {
                          _toast(
                            'Enter a role name and select at least 1 capability',
                            isError: true,
                          );
                          return;
                        }
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(chamaSetupRepositoryProvider)
                              .createCustomRole(
                                groupId: active.groupId,
                                name: roleName,
                                permissions: selectedPerms.toList(),
                              );
                          await _loadCustomRoles(active.groupId);
                          _toast(
                            'Created "$roleName" role!',
                            subtitle: 'Now assignable to any member',
                          );
                        } on Object catch (e) {
                          _toast(
                            ChamaSetupRepository.extractError(e, 'Could not create custom role'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                      icon: const Icon(Icons.add_moderator_rounded),
                      label: const Text('Save Custom Role'),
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

  Future<void> _openAddMemberSheet(MobileMembership active) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var selectedLabel = 'Member';
    var sendWhatsappAfter = true;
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
                    decoration: const InputDecoration(labelText: 'Primary Role'),
                    items: [
                      for (final (label, _, _) in _roleChoices)
                        DropdownMenuItem(value: label, child: Text(label)),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedLabel = val);
                    },
                  ),
                  const Gap(8),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Send WhatsApp invite link right after adding',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Opens your WhatsApp pre-filled to their phone number',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: sendWhatsappAfter,
                    onChanged: (v) => setModalState(() => sendWhatsappAfter = v),
                  ),
                  const Gap(16),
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
                          if (sendWhatsappAfter) {
                            final msg = HazinaExternalLauncher.buildInviteMessage(
                              chamaName: active.groupName,
                              inviteCode: active.inviteCode,
                              recipientName: fullName,
                            );
                            await HazinaExternalLauncher.openWhatsApp(
                              kenyanPhone: phone,
                              message: msg,
                            );
                          }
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
                      label: Text(sendWhatsappAfter ? 'Add & Send WhatsApp Invite' : 'Add Member'),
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

    var selectedPrimaryLabel =
        _roleChoices
            .where((c) => member.role.toUpperCase().contains(c.$2))
            .map((c) => c.$1)
            .firstOrNull ??
        'Member';
    final selectedExtraRoles = <String>{};
    String? selectedCustomRoleId;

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
              padding: EdgeInsets.fromLTRB(22, 4, 22, bottomPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${member.phone} · Current: ${member.role}',
                    style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(16),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedPrimaryLabel,
                    decoration: const InputDecoration(labelText: 'Primary Role'),
                    items: [
                      for (final (label, _, _) in _roleChoices)
                        DropdownMenuItem(value: label, child: Text(label)),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedPrimaryLabel = val);
                    },
                  ),
                  const Gap(14),
                  Text(
                    'Additional Roles (Multi-Role for Small Groups)',
                    style: Theme.of(ctx).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (code, label) in _extraRoleOptions)
                        FilterChip(
                          label: Text(label),
                          selected: selectedExtraRoles.contains(code),
                          onSelected: (checked) {
                            setModalState(() {
                              if (checked) {
                                selectedExtraRoles.add(code);
                              } else {
                                selectedExtraRoles.remove(code);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                  if (_customRoles.isNotEmpty) ...[
                    const Gap(14),
                    DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: selectedCustomRoleId,
                      decoration: const InputDecoration(labelText: 'Custom Role (optional)'),
                      items: [
                        const DropdownMenuItem<String?>(child: Text('None')),
                        for (final cr in _customRoles)
                          DropdownMenuItem<String?>(
                            value: cr['id']?.toString(),
                            child: Text(cr['name']?.toString() ?? 'Custom Role'),
                          ),
                      ],
                      onChanged: (val) => setModalState(() => selectedCustomRoleId = val),
                    ),
                  ],
                  const Gap(18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final choice = _roleChoices.firstWhere((c) => c.$1 == selectedPrimaryLabel);
                        Navigator.of(sheetCtx).pop();
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(chamaSetupRepositoryProvider)
                              .updateMemberRole(
                                groupId: active.groupId,
                                membershipId: member.id,
                                role: choice.$2,
                                isAssistant: choice.$3,
                                extraRoles: selectedExtraRoles
                                    .where((r) => r != choice.$2)
                                    .toList(),
                                customRoleId: selectedCustomRoleId,
                                updateCustomRole: true,
                              );
                          _toast('Roles updated', subtitle: '${member.fullName} saved');
                        } on Object catch (e) {
                          _toast(
                            ChamaSetupRepository.extractError(e, 'Could not update roles'),
                            isError: true,
                          );
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Member Roles'),
                    ),
                  ),
                  const Gap(10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        final msg = HazinaExternalLauncher.buildInviteMessage(
                          chamaName: active.groupName,
                          inviteCode: active.inviteCode,
                          recipientName: member.fullName,
                        );
                        final opened = await HazinaExternalLauncher.openWhatsApp(
                          kenyanPhone: member.phone,
                          message: msg,
                        );
                        _toast(
                          opened ? 'Opening WhatsApp...' : 'WhatsApp invite copied!',
                          subtitle: 'Sending to ${member.fullName}',
                        );
                      },
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: Text('Send WhatsApp Invite to ${member.fullName.split(' ').first}'),
                    ),
                  ),
                  if (!isSelf) ...[
                    const Gap(14),
                    Divider(color: colorScheme.outlineVariant),
                    const Gap(10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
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

    if (_loadedGroupId != active.groupId) {
      _loadedGroupId = active.groupId;
      unawaited(_loadCustomRoles(active.groupId));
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                            IconButton(
                              tooltip: 'Copy invite link',
                              onPressed: () async {
                                final msg = HazinaExternalLauncher.buildInviteMessage(
                                  chamaName: active.groupName,
                                  inviteCode: active.inviteCode,
                                );
                                await Clipboard.setData(ClipboardData(text: msg));
                                _toast('Invite link copied!', subtitle: active.inviteCode);
                              },
                              icon: const Icon(Icons.copy_rounded, size: 19),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final msg = HazinaExternalLauncher.buildInviteMessage(
                                  chamaName: active.groupName,
                                  inviteCode: active.inviteCode,
                                );
                                final opened = await HazinaExternalLauncher.openWhatsApp(
                                  message: msg,
                                );
                                _toast(
                                  opened ? 'Opening WhatsApp...' : 'Invite copied for WhatsApp!',
                                  subtitle: active.inviteCode,
                                );
                              },
                              icon: const Icon(Icons.chat_rounded, size: 16),
                              label: const Text('WhatsApp'),
                            ),
                          ],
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
                      label: const Text('Edit Chama, M-Pesa Channel & Pots'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(22),

        // 2. Custom Roles Management Card
        HazinaFadeSlide(
          index: 1,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Custom Roles',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _busy
                            ? null
                            : () => unawaited(_openCreateCustomRoleSheet(active)),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New Role'),
                      ),
                    ],
                  ),
                  const Gap(4),
                  Text(
                    'Create custom leadership roles (e.g. "Leader" combining Treasurer & Secretary).',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  if (_customRoles.isNotEmpty) ...[
                    const Gap(12),
                    for (final cr in _customRoles)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          cr['name']?.toString() ?? 'Custom Role',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          (cr['permissions'] as List<dynamic>? ?? const [])
                              .map((e) => e.toString().replaceAll('_', ' '))
                              .join(' · '),
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: colorScheme.error,
                            size: 20,
                          ),
                          onPressed: _busy
                              ? null
                              : () async {
                                  final id = cr['id']?.toString() ?? '';
                                  if (id.isEmpty) return;
                                  setState(() => _busy = true);
                                  try {
                                    await ref
                                        .read(chamaSetupRepositoryProvider)
                                        .deleteCustomRole(
                                          groupId: active.groupId,
                                          customRoleId: id,
                                        );
                                    await _loadCustomRoles(active.groupId);
                                    _toast('Custom role deleted');
                                  } on Object catch (e) {
                                    _toast(
                                      ChamaSetupRepository.extractError(e, 'Could not delete role'),
                                      isError: true,
                                    );
                                  } finally {
                                    if (mounted) setState(() => _busy = false);
                                  }
                                },
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const Gap(24),

        // 3. Members & Multi-Role Roster
        HazinaFadeSlide(
          index: 2,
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
                'Tap any member to assign multiple roles, custom roles, send a WhatsApp invite, or remove them.',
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
