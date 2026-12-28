import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class ChamaOnboardingSettingsScreen extends ConsumerStatefulWidget {
  const new({this.groupId, super.key});

  /// Null when setting up a brand-new Chama; non-null when editing an existing Chama on demand.
  final String? groupId;

  @override
  ConsumerState<ChamaOnboardingSettingsScreen> createState() =>
      _ChamaOnboardingSettingsScreenState();
}

class _ChamaOnboardingSettingsScreenState extends ConsumerState<ChamaOnboardingSettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _interestCtrl = TextEditingController(text: '10');
  final _multiplierCtrl = TextEditingController(text: '3');
  final _maxLoanCapCtrl = TextEditingController();

  bool _enableLoans = false;
  String _interestType = 'FLAT';
  String _inviteCode = '';
  bool _loadingDetails = false;
  bool _saving = false;

  final List<DraftRuleInput> _draftRules = [
    const DraftRuleInput(
      name: 'Monthly Merry-Go-Round',
      amount: '1000.00',
      frequency: 'MONTHLY',
      isMandatory: false,
      isMerryGoRound: true,
    ),
    const DraftRuleInput(
      name: 'Weekly Kitty',
      amount: '50.00',
      frequency: 'WEEKLY',
      isMandatory: true,
      isMerryGoRound: false,
    ),
  ];

  final List<DraftMemberInput> _draftMembers = [];

  bool get _isEditMode => widget.groupId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      unawaited(_loadExistingGroup());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _interestCtrl.dispose();
    _multiplierCtrl.dispose();
    _maxLoanCapCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExistingGroup() async {
    setState(() => _loadingDetails = true);
    try {
      final data = await ref.read(chamaSetupRepositoryProvider).fetchGroupDetails(widget.groupId!);
      if (!mounted) return;
      setState(() {
        _nameCtrl.text = data['name']?.toString() ?? '';
        _descCtrl.text = data['description']?.toString() ?? '';
        _enableLoans = data['enableLoans'] as bool? ?? false;
        _interestCtrl.text =
            (double.tryParse(data['loanInterestRatePercent']?.toString() ?? '10') ?? 10)
                .toStringAsFixed(0);
        _interestType = data['loanInterestType']?.toString() ?? 'FLAT';
        _multiplierCtrl.text = (double.tryParse(data['maxLoanMultiplier']?.toString() ?? '3') ?? 3)
            .toStringAsFixed(0);
        _maxLoanCapCtrl.text = data['maxLoanAmount']?.toString() ?? '';
        _inviteCode = data['inviteCode']?.toString() ?? '';
      });
    } on Object {
      if (mounted) {
        _notify('Offline — showing cached Chama rules & members');
      }
    } finally {
      if (mounted) setState(() => _loadingDetails = false);
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openAddRuleSheet() async {
    final nameCtrl = TextEditingController();
    final amtCtrl = TextEditingController(text: '1000');
    final occasionCtrl = TextEditingController();
    var frequency = 'MONTHLY';
    var isMandatory = true;
    var isMerryGoRound = false;
    final occasions = <DraftOccasionItem>[];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Contribution Rule',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Contribution Name',
                      hintText: 'e.g. Monthly Cousins Pot or Weekly 50-Bob Kitty',
                    ),
                  ),
                  const Gap(12),
                  TextField(
                    controller: amtCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount per Member (KES)',
                      hintText: '1000',
                    ),
                  ),
                  const Gap(14),
                  Text(
                    'How often does it run?',
                    style: Theme.of(ctx).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (code, label) in const [
                        ('WEEKLY', 'Weekly'),
                        ('BIWEEKLY', 'Bi-Weekly'),
                        ('MONTHLY', 'Monthly'),
                        ('ONE_OFF', 'One-Off'),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: frequency == code,
                          onSelected: (_) => setSheetState(() => frequency = code),
                        ),
                    ],
                  ),
                  const Gap(8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mandatory for all members'),
                    subtitle: Text(
                      isMandatory
                          ? 'Every active member contributes automatically'
                          : 'Optional — members opt in at the start of the cycle',
                    ),
                    value: isMandatory,
                    onChanged: (val) => setSheetState(() => isMandatory = val),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Merry-Go-Round rotational payout'),
                    subtitle: const Text('Collected pool goes to a member or special occasion'),
                    value: isMerryGoRound,
                    onChanged: (val) => setSheetState(() => isMerryGoRound = val),
                  ),
                  if (isMerryGoRound) ...[
                    const Gap(8),
                    Text(
                      'Special Occasion Rounds (optional)',
                      style: Theme.of(ctx).textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Gap(4),
                    Text(
                      'Add community rounds like End-of-Year Party or Education Fund.',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const Gap(8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: occasionCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Occasion Title',
                              hintText: 'e.g. End-of-Year Party',
                            ),
                          ),
                        ),
                        const Gap(8),
                        FilledButton.tonal(
                          onPressed: () {
                            final title = occasionCtrl.text.trim();
                            if (title.length < 2) return;
                            setSheetState(() {
                              occasions.add(DraftOccasionItem(occasionTitle: title));
                              occasionCtrl.clear();
                            });
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    if (occasions.isNotEmpty) ...[
                      const Gap(8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < occasions.length; i++)
                            InputChip(
                              label: Text(occasions[i].occasionTitle),
                              onDeleted: () => setSheetState(() => occasions.removeAt(i)),
                            ),
                        ],
                      ),
                    ],
                  ],
                  const Gap(18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final rawName = nameCtrl.text.trim();
                        final parsedAmt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                        if (rawName.length < 2 || parsedAmt <= 0) return;

                        final draft = DraftRuleInput(
                          name: rawName,
                          amount: parsedAmt.toStringAsFixed(2),
                          frequency: frequency,
                          isMandatory: isMandatory,
                          isMerryGoRound: isMerryGoRound,
                          specialOccasions: List<DraftOccasionItem>.from(occasions),
                        );

                        if (_isEditMode) {
                          try {
                            await ref
                                .read(chamaSetupRepositoryProvider)
                                .addContributionRule(groupId: widget.groupId!, rule: draft);
                            if (!sheetCtx.mounted) return;
                            Navigator.of(sheetCtx).pop();
                            _notify('Added "${draft.name}" contribution rule');
                          } on Object catch (e) {
                            _notify(ChamaSetupRepository.extractError(e, 'Could not add rule'));
                          }
                        } else {
                          setState(() => _draftRules.add(draft));
                          Navigator.of(sheetCtx).pop();
                        }
                      },
                      child: const Text('Save Contribution Rule'),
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

  Future<void> _openAddMemberSheet() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var role = 'MEMBER';
    var isAssistant = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final supportsAssistant = role == 'CHAIR' || role == 'SECRETARY';

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Member by Phone',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Gap(4),
                  Text(
                    'When they sign up with this phone number, Hazina links their Chama account & role automatically.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const Gap(14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g. Brian Mwangi',
                    ),
                  ),
                  const Gap(12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Kenyan Phone Number',
                      hintText: '0712345678',
                    ),
                  ),
                  const Gap(14),
                  Text(
                    'Segregated Chama Role',
                    style: Theme.of(ctx).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in const ['MEMBER', 'TREASURER', 'SECRETARY', 'CHAIR'])
                        ChoiceChip(
                          label: Text(r),
                          selected: role == r,
                          onSelected: (_) => setSheetState(() {
                            role = r;
                            if (r != 'CHAIR' && r != 'SECRETARY') {
                              isAssistant = false;
                            }
                          }),
                        ),
                    ],
                  ),
                  if (supportsAssistant)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Assign as Assistant $role'),
                      subtitle: Text('Shares $role permissions with clear Assistant title'),
                      value: isAssistant,
                      onChanged: (val) => setSheetState(() => isAssistant = val),
                    ),
                  const Gap(16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (nameCtrl.text.trim().length < 2 || phoneCtrl.text.trim().length < 9) {
                          return;
                        }
                        final member = DraftMemberInput(
                          fullName: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          role: role,
                          isAssistant: supportsAssistant && isAssistant,
                        );

                        if (_isEditMode) {
                          try {
                            await ref
                                .read(chamaSetupRepositoryProvider)
                                .manualAddMember(groupId: widget.groupId!, member: member);
                            if (!sheetCtx.mounted) return;
                            Navigator.of(sheetCtx).pop();
                            _notify('${member.fullName} added (${member.displayRole})');
                          } on Object catch (e) {
                            _notify(ChamaSetupRepository.extractError(e, 'Could not add member'));
                          }
                        } else {
                          setState(() => _draftMembers.add(member));
                          Navigator.of(sheetCtx).pop();
                        }
                      },
                      child: const Text('Add Member'),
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

  Future<void> _openRoleEditorDialog(MemberItem member) async {
    if (!_isEditMode) return;
    var selectedRole = member.role.replaceFirst('Assistant ', '');
    if (!const ['CHAIR', 'TREASURER', 'SECRETARY', 'MEMBER'].contains(selectedRole)) {
      selectedRole = 'MEMBER';
    }
    var isAssistant = member.role.startsWith('Assistant ');

    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            final supportsAssistant = selectedRole == 'CHAIR' || selectedRole == 'SECRETARY';
            return AlertDialog(
              title: Text('Role for ${member.fullName}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in const ['MEMBER', 'TREASURER', 'SECRETARY', 'CHAIR'])
                        ChoiceChip(
                          label: Text(r),
                          selected: selectedRole == r,
                          onSelected: (_) => setDlgState(() {
                            selectedRole = r;
                            if (r != 'CHAIR' && r != 'SECRETARY') isAssistant = false;
                          }),
                        ),
                    ],
                  ),
                  if (supportsAssistant) ...[
                    const Gap(10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Assistant $selectedRole'),
                      value: isAssistant,
                      onChanged: (v) => setDlgState(() => isAssistant = v),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dlgCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    try {
                      await ref
                          .read(chamaSetupRepositoryProvider)
                          .updateMemberRole(
                            groupId: widget.groupId!,
                            membershipId: member.id,
                            role: selectedRole,
                            isAssistant: supportsAssistant && isAssistant,
                          );
                      if (!dlgCtx.mounted) return;
                      Navigator.of(dlgCtx).pop();
                      _notify('Updated role for ${member.fullName}');
                    } on Object catch (e) {
                      _notify(ChamaSetupRepository.extractError(e, 'Could not update role'));
                    }
                  },
                  child: const Text('Update Role'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveForm() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 3) {
      _notify('Enter a Chama name (at least 3 characters)');
      return;
    }

    final interest = double.tryParse(_interestCtrl.text.trim()) ?? 10;
    final multiplier = double.tryParse(_multiplierCtrl.text.trim()) ?? 3;
    final rawCap = _maxLoanCapCtrl.text.trim();
    final formattedCap = rawCap.isEmpty
        ? null
        : (double.tryParse(rawCap)?.toStringAsFixed(2) ?? rawCap);

    setState(() => _saving = true);
    try {
      final repo = ref.read(chamaSetupRepositoryProvider);
      if (_isEditMode) {
        await repo.updateChamaSettings(
          groupId: widget.groupId!,
          name: name,
          description: _descCtrl.text,
          enableLoans: _enableLoans,
          loanInterestRatePercent: interest,
          loanInterestType: _interestType,
          maxLoanMultiplier: multiplier,
          maxLoanAmount: formattedCap,
        );
        if (!mounted) return;
        _notify('Chama settings updated!');
        Navigator.of(context).pop();
      } else {
        final created = await repo.createChama(
          name: name,
          description: _descCtrl.text,
          enableLoans: _enableLoans,
          loanInterestRatePercent: interest,
          loanInterestType: _interestType,
          maxLoanMultiplier: multiplier,
          maxLoanAmount: formattedCap,
          rules: _draftRules,
          initialMembers: _draftMembers,
        );
        if (!mounted) return;
        final code = created['inviteCode']?.toString() ?? '';
        await _showCreatedInviteSheet(name, code);
        if (!mounted) return;
        Navigator.of(context).pop();
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not save Chama setup'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showCreatedInviteSheet(String chamaName, String inviteCode) async {
    final shareText = 'Join "$chamaName" on Hazina! Invite Code: $inviteCode';
    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
          title: Text('$chamaName is Ready!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Share this invite code or link with your Chama members:'),
              const Gap(12),
              SelectableText(
                inviteCode,
                style: Theme.of(dlgCtx).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Gap(4),
              Text(
                'https://hazina.app/join/$inviteCode',
                style: Theme.of(dlgCtx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: shareText));
                if (!dlgCtx.mounted) return;
                Navigator.of(dlgCtx).pop();
                _notify('Invite link copied to clipboard');
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy Invite'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dlgCtx).pop(),
              child: const Text('Open Chama'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final liveRules = _isEditMode
        ? (ref.watch(groupRulesStreamProvider(widget.groupId!)).value ?? const <RulePotItem>[])
        : const <RulePotItem>[];
    final liveMembers = _isEditMode
        ? (ref.watch(groupMembersStreamProvider(widget.groupId!)).value ?? const <MemberItem>[])
        : const <MemberItem>[];

    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Chama Settings & Rules' : 'Set Up Your Chama')),
      body: _loadingDetails
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                // 1. Chama Name & Identity
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Chama Identity',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Gap(12),
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Chama or Group Name',
                            hintText: 'e.g. Wamuyu Cousins Chama',
                          ),
                        ),
                        const Gap(12),
                        TextField(
                          controller: _descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Short Purpose (optional)',
                            hintText: 'Family merry-go-round & weekly welfare pot',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(14),

                // 2. Contribution Rules & Schedule
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '2. Contributions & Schedule',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Set weekly, bi-weekly, or monthly pots (mandatory or opt-in)',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => unawaited(_openAddRuleSheet()),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        const Gap(12),
                        if (_isEditMode) ...[
                          if (liveRules.isEmpty)
                            Text(
                              'No contribution rules yet — tap Add to create one.',
                              style: textTheme.bodySmall,
                            ),
                          for (final rule in liveRules)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: colorScheme.outlineVariant),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          rule.name,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${formatKes(rule.amount)} · ${rule.frequency}',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Gap(6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _MiniPill(
                                        label: rule.isMandatory
                                            ? 'Mandatory for All'
                                            : 'Optional (Opt-In)',
                                        tone: rule.isMandatory
                                            ? colorScheme.primaryContainer
                                            : colorScheme.secondaryContainer,
                                        onTone: rule.isMandatory
                                            ? colorScheme.onPrimaryContainer
                                            : colorScheme.onSecondaryContainer,
                                      ),
                                      if (rule.isMerryGoRound)
                                        _MiniPill(
                                          label: 'Merry-Go-Round',
                                          tone: colorScheme.tertiaryContainer,
                                          onTone: colorScheme.onTertiaryContainer,
                                        ),
                                    ],
                                  ),
                                  if (!rule.isMandatory) ...[
                                    const Gap(6),
                                    SwitchListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text('Lock cycle opt-in list'),
                                      value: rule.isOptInLocked,
                                      onChanged: (locked) => unawaited(
                                        ref
                                            .read(chamaSetupRepositoryProvider)
                                            .updateRule(
                                              groupId: widget.groupId!,
                                              ruleId: rule.id,
                                              isOptInLocked: locked,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ] else ...[
                          for (var i = 0; i < _draftRules.length; i++)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: colorScheme.outlineVariant),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _draftRules[i].name,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Gap(4),
                                        Text(
                                          '${formatKes(_draftRules[i].amount)} · ${_draftRules[i].frequency} · '
                                          '${_draftRules[i].isMandatory ? 'Mandatory' : 'Optional Opt-In'}'
                                          '${_draftRules[i].isMerryGoRound ? ' · Merry-Go-Round' : ''}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove rule',
                                    onPressed: _draftRules.length <= 1
                                        ? null
                                        : () => setState(() => _draftRules.removeAt(i)),
                                    icon: const Icon(Icons.close_rounded, size: 18),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Gap(14),

                // 3. Loans Policy Toggle
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '3. Offer Loans in this Chama',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            _enableLoans
                                ? 'Members can request loans under the rules below'
                                : 'Off — loan tabs & cards are hidden for members (change anytime)',
                          ),
                          value: _enableLoans,
                          onChanged: (val) => setState(() => _enableLoans = val),
                        ),
                        if (_enableLoans) ...[
                          const Divider(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _interestCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'Interest Rate (%)'),
                                ),
                              ),
                              const Gap(10),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _interestType,
                                  decoration: const InputDecoration(labelText: 'Interest Type'),
                                  items: const [
                                    DropdownMenuItem(value: 'FLAT', child: Text('Flat Rate')),
                                    DropdownMenuItem(
                                      value: 'REDUCING_BALANCE',
                                      child: Text('Reducing'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _interestType = v);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const Gap(12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _multiplierCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Max Multiplier (x Savings)',
                                  ),
                                ),
                              ),
                              const Gap(10),
                              Expanded(
                                child: TextField(
                                  controller: _maxLoanCapCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Max Loan Cap (KES, optional)',
                                    hintText: 'e.g. 50000',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Gap(14),

                // 4. Add Members & Roles + Invite Link
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '4. Members, Roles & Invite Link',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Add officials/members by phone or share an invite code',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => unawaited(_openAddMemberSheet()),
                              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                              label: const Text('By Phone'),
                            ),
                          ],
                        ),
                        const Gap(12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.link_rounded, color: colorScheme.onPrimaryContainer),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  _isEditMode && _inviteCode.isNotEmpty
                                      ? 'Invite Code: $_inviteCode\nhttps://hazina.app/join/$_inviteCode'
                                      : 'A shareable invite code & link will be generated as soon as you launch this Chama.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_isEditMode && _inviteCode.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(
                                        text:
                                            'Join "${_nameCtrl.text}" on Hazina with code $_inviteCode (https://hazina.app/join/$_inviteCode)',
                                      ),
                                    );
                                    _notify('Invite link copied!');
                                  },
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  label: const Text('Copy'),
                                ),
                            ],
                          ),
                        ),
                        const Gap(12),
                        if (_isEditMode) ...[
                          for (final m in liveMembers)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: colorScheme.secondaryContainer,
                                child: Text(
                                  m.fullName.isNotEmpty ? m.fullName[0] : 'M',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                              title: Text(
                                m.fullName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(m.phone),
                              trailing: ActionChip(
                                label: Text(m.role, style: const TextStyle(fontSize: 11)),
                                onPressed: () => unawaited(_openRoleEditorDialog(m)),
                              ),
                            ),
                        ] else if (_draftMembers.isNotEmpty) ...[
                          for (var i = 0; i < _draftMembers.length; i++)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(_draftMembers[i].fullName),
                              subtitle: Text(
                                '${_draftMembers[i].phone} · ${_draftMembers[i].displayRole}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () => setState(() => _draftMembers.removeAt(i)),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _saving ? null : () => unawaited(_saveForm()),
            icon: Icon(_isEditMode ? Icons.check_circle_outline_rounded : Icons.rocket_launch),
            label: Text(
              _saving ? 'Saving...' : (_isEditMode ? 'Save Chama Settings' : 'Launch Chama'),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const new({required this.label, required this.tone, required this.onTone});

  final String label;
  final Color tone;
  final Color onTone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(color: onTone, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
