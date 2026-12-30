import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:flutter_starter/shared/widgets/sync_status_badge.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Translated from Stitch `SetUpYourChama.html` — completely generic, blank-by-default
/// Chama onboarding & on-demand settings screen with unlimited contribution frequencies.
class ChamaOnboardingSettingsScreen extends ConsumerStatefulWidget {
  const new({this.groupId, super.key});

  /// Null when creating a brand-new Chama; non-null when editing an existing Chama on demand.
  final String? groupId;

  @override
  ConsumerState<ChamaOnboardingSettingsScreen> createState() =>
      _ChamaOnboardingSettingsScreenState();
}

class _ChamaOnboardingSettingsScreenState extends ConsumerState<ChamaOnboardingSettingsScreen> {
  // 1. Chama Identity & Collection Point (blank by default — never hardcoded!)
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _collectionChannelType = 'SEND_MONEY';
  final _collectionNumberCtrl = TextEditingController();
  final _collectionAccountRefCtrl = TextEditingController();

  // 2. Inline Contribution Rule Builder (generic, user defines their own terms)
  final _ruleNameCtrl = TextEditingController();
  final _ruleAmtCtrl = TextEditingController();
  final _customCountCtrl = TextEditingController(text: '2');
  final _customLabelCtrl = TextEditingController();
  final _occasionCtrl = TextEditingController();
  final _dueDayCtrl = TextEditingController(text: '5');
  final _graceDaysCtrl = TextEditingController(text: '3');
  final _lateFineCtrl = TextEditingController();

  String _selectedFrequency = 'MONTHLY';
  String _customUnit = 'WEEKS';
  bool _ruleIsMandatory = true;
  bool _ruleIsMerryGoRound = false;
  bool _ruleHasGraceFine = false;
  final List<DraftOccasionItem> _inlineOccasions = [];
  final List<DraftRuleInput> _addedRules = [];

  // 3. Offer Loans (off by default, progressive disclosure)
  final _interestCtrl = TextEditingController(text: '10');
  final _maxLoanCapCtrl = TextEditingController();
  final _multiplierCtrl = TextEditingController(text: '3');
  bool _enableLoans = false;
  String _interestType = 'FLAT';

  // 4. Members & Segregated Roles
  final _memberNameCtrl = TextEditingController();
  final _memberPhoneCtrl = TextEditingController();
  String _selectedRoleOption = 'Member';
  final List<DraftMemberInput> _addedMembers = [];

  String _inviteCode = '';
  bool _loadingDetails = false;
  bool _saving = false;

  bool get _isEditMode => widget.groupId != null;

  static const _cadenceOptions = [
    ('DAILY', 'Daily'),
    ('WEEKLY', 'Weekly'),
    ('BIWEEKLY', 'Bi-Weekly'),
    ('THRICE_MONTHLY', 'Thrice / Month'),
    ('MONTHLY', 'Monthly'),
    ('QUARTERLY', 'Quarterly'),
    ('SEMI_ANNUAL', 'Half-Yearly'),
    ('YEARLY', 'Yearly'),
    ('AD_HOC', 'Ad-Hoc'),
    ('ONE_OFF', 'One-Off'),
    ('CUSTOM', 'Custom...'),
  ];

  static const _genericTemplates = [
    ('Merry-Go-Round', true, false),
    ('Welfare / Emergency', false, true),
    ('Group Savings', false, true),
    ('Event / Goal Pot', false, false),
  ];

  static const _roleOptions = [
    'Member',
    'Chair',
    'Assistant Chair',
    'Treasurer',
    'Secretary',
    'Assistant Secretary',
  ];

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
    _collectionNumberCtrl.dispose();
    _collectionAccountRefCtrl.dispose();
    _ruleNameCtrl.dispose();
    _ruleAmtCtrl.dispose();
    _customCountCtrl.dispose();
    _customLabelCtrl.dispose();
    _occasionCtrl.dispose();
    _dueDayCtrl.dispose();
    _graceDaysCtrl.dispose();
    _lateFineCtrl.dispose();
    _interestCtrl.dispose();
    _maxLoanCapCtrl.dispose();
    _multiplierCtrl.dispose();
    _memberNameCtrl.dispose();
    _memberPhoneCtrl.dispose();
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
        _collectionChannelType = data['collectionChannelType']?.toString() ?? 'SEND_MONEY';
        _collectionNumberCtrl.text = data['collectionChannelNumber']?.toString() ?? '';
        _collectionAccountRefCtrl.text = data['collectionAccountRef']?.toString() ?? '';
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

  void _applyGenericSuggestion(String suggestedTitle, bool isMgr, bool isMandatory) {
    setState(() {
      if (_ruleNameCtrl.text.trim().isEmpty) {
        _ruleNameCtrl.text = suggestedTitle;
      } else {
        _ruleNameCtrl.text = suggestedTitle;
      }
      _ruleIsMerryGoRound = isMgr;
      _ruleIsMandatory = isMandatory;
    });
  }

  DraftRuleInput? _buildCurrentInlineRule() {
    final rawName = _ruleNameCtrl.text.trim();
    final sanitizedAmount = sanitizeMoneyInput(_ruleAmtCtrl.text);
    if (rawName.isEmpty && sanitizedAmount == '0.00') {
      return null;
    }
    final effectiveName = rawName.isNotEmpty ? rawName : 'Regular Contribution';
    if (sanitizedAmount == '0.00') {
      return null;
    }

    final customCount = int.tryParse(_customCountCtrl.text.trim()) ?? 1;
    final customLabel = _customLabelCtrl.text.trim();
    final parsedDueDay = _ruleHasGraceFine ? int.tryParse(_dueDayCtrl.text.trim()) : null;
    final parsedGrace = _ruleHasGraceFine ? (int.tryParse(_graceDaysCtrl.text.trim()) ?? 0) : 0;
    final parsedFine = _ruleHasGraceFine ? sanitizeMoneyInput(_lateFineCtrl.text) : '0.00';

    return DraftRuleInput(
      name: effectiveName,
      amount: sanitizedAmount,
      frequency: _selectedFrequency,
      frequencyLabel: _selectedFrequency == 'CUSTOM' && customLabel.isNotEmpty ? customLabel : null,
      customIntervalCount: _selectedFrequency == 'CUSTOM' ? customCount.clamp(1, 365) : null,
      customIntervalUnit: _selectedFrequency == 'CUSTOM' ? _customUnit : null,
      dueDayOfMonth: parsedDueDay?.clamp(1, 31),
      gracePeriodDays: parsedGrace.clamp(0, 60),
      lateFineAmount: parsedFine,
      isMandatory: _ruleIsMandatory,
      isMerryGoRound: _ruleIsMerryGoRound,
      specialOccasions: List<DraftOccasionItem>.from(_inlineOccasions),
    );
  }

  Future<void> _commitInlineRule() async {
    final draft = _buildCurrentInlineRule();
    if (draft == null) {
      _notify('Enter a contribution amount (and name) first');
      return;
    }

    if (_isEditMode) {
      setState(() => _saving = true);
      try {
        await ref
            .read(chamaSetupRepositoryProvider)
            .addContributionRule(groupId: widget.groupId!, rule: draft);
        _clearInlineRuleFields();
        _notify('Added "${draft.name}" (${draft.displayCadence})');
      } on Object catch (e) {
        _notify(ChamaSetupRepository.extractError(e, 'Could not add contribution rule'));
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    } else {
      setState(() {
        _addedRules.add(draft);
        _clearInlineRuleFields();
      });
    }
  }

  void _clearInlineRuleFields() {
    _ruleNameCtrl.clear();
    _ruleAmtCtrl.clear();
    _customLabelCtrl.clear();
    _occasionCtrl.clear();
    _lateFineCtrl.clear();
    _ruleHasGraceFine = false;
    _inlineOccasions.clear();
  }

  (String, bool) _parseRoleOption(String option) {
    return switch (option) {
      'Chair' => ('CHAIR', false),
      'Assistant Chair' => ('CHAIR', true),
      'Treasurer' => ('TREASURER', false),
      'Secretary' => ('SECRETARY', false),
      'Assistant Secretary' => ('SECRETARY', true),
      _ => ('MEMBER', false),
    };
  }

  DraftMemberInput? _buildCurrentInlineMember() {
    final phone = _memberPhoneCtrl.text.trim();
    if (phone.isEmpty) return null;
    final rawName = _memberNameCtrl.text.trim();
    final fallbackName = 'Member ${phone.substring(phone.length.clamp(4, phone.length) - 4)}';
    final (role, isAsst) = _parseRoleOption(_selectedRoleOption);
    return DraftMemberInput(
      fullName: rawName.length >= 2 ? rawName : fallbackName,
      phone: phone,
      role: role,
      isAssistant: isAsst,
    );
  }

  Future<void> _commitInlineMember() async {
    final member = _buildCurrentInlineMember();
    if (member == null || member.phone.replaceAll(RegExp(r'\D'), '').length < 9) {
      _notify('Enter a valid Kenyan phone number (e.g. 0712 345 678)');
      return;
    }

    if (_isEditMode) {
      setState(() => _saving = true);
      try {
        await ref
            .read(chamaSetupRepositoryProvider)
            .manualAddMember(groupId: widget.groupId!, member: member);
        _memberNameCtrl.clear();
        _memberPhoneCtrl.clear();
        _notify('Added ${member.fullName} (${member.displayRole})');
      } on Object catch (e) {
        _notify(ChamaSetupRepository.extractError(e, 'Could not add member'));
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    } else {
      setState(() {
        _addedMembers.add(member);
        _memberNameCtrl.clear();
        _memberPhoneCtrl.clear();
      });
    }
  }

  Future<void> _saveForm() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      _notify('Enter your Chama name first');
      return;
    }

    // Auto-capture any filled inline contribution or phone number so users never lose input!
    final pendingInlineRule = _buildCurrentInlineRule();
    if (!_isEditMode && _ruleNameCtrl.text.trim().isNotEmpty && pendingInlineRule == null) {
      _notify('Enter the KES amount for "${_ruleNameCtrl.text.trim()}"');
      return;
    }

    final rulesToSave = <DraftRuleInput>[..._addedRules, ?pendingInlineRule];

    final pendingInlineMember = _buildCurrentInlineMember();
    final membersToSave = <DraftMemberInput>[
      ..._addedMembers,
      if (pendingInlineMember != null &&
          pendingInlineMember.phone.replaceAll(RegExp(r'\D'), '').length >= 9)
        pendingInlineMember,
    ];

    final interest = double.tryParse(_interestCtrl.text.trim()) ?? 10;
    final multiplier = double.tryParse(_multiplierCtrl.text.trim()) ?? 3;
    final maxCap = _maxLoanCapCtrl.text.trim();

    setState(() => _saving = true);
    try {
      final repo = ref.read(chamaSetupRepositoryProvider);
      if (_isEditMode) {
        if (pendingInlineRule != null) {
          await repo.addContributionRule(groupId: widget.groupId!, rule: pendingInlineRule);
          _clearInlineRuleFields();
        }
        if (pendingInlineMember != null &&
            pendingInlineMember.phone.replaceAll(RegExp(r'\D'), '').length >= 9) {
          await repo.manualAddMember(groupId: widget.groupId!, member: pendingInlineMember);
          _memberNameCtrl.clear();
          _memberPhoneCtrl.clear();
        }
        await repo.updateChamaSettings(
          groupId: widget.groupId!,
          name: name,
          description: _descCtrl.text,
          enableLoans: _enableLoans,
          loanInterestRatePercent: interest,
          loanInterestType: _interestType,
          maxLoanMultiplier: multiplier,
          maxLoanAmount: maxCap,
          collectionChannelType: _collectionChannelType,
          collectionChannelNumber: _collectionNumberCtrl.text,
          collectionAccountRef: _collectionAccountRefCtrl.text,
        );
        if (!mounted) return;
        _notify('Chama setup saved!');
        Navigator.of(context).pop();
      } else {
        final created = await repo.createChama(
          name: name,
          description: _descCtrl.text,
          enableLoans: _enableLoans,
          loanInterestRatePercent: interest,
          loanInterestType: _interestType,
          maxLoanMultiplier: multiplier,
          maxLoanAmount: maxCap,
          collectionChannelType: _collectionChannelType,
          collectionChannelNumber: _collectionNumberCtrl.text,
          collectionAccountRef: _collectionAccountRefCtrl.text,
          rules: rulesToSave,
          initialMembers: membersToSave,
        );
        if (!mounted) return;
        final code = created['inviteCode']?.toString() ?? '';
        final offlineQueued = created['offlineQueued'] == true;
        await _showCreatedDialog(name, code, offlineQueued: offlineQueued);
        if (!mounted) return;
        Navigator.of(context).pop();
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not save Chama setup'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showCreatedDialog(
    String chamaName,
    String inviteCode, {
    required bool offlineQueued,
  }) async {
    final shareText = HazinaExternalLauncher.buildInviteMessage(
      chamaName: chamaName,
      inviteCode: inviteCode,
    );
    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
          title: Text('$chamaName is Ready!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offlineQueued
                    ? 'Saved locally offline and queued to sync automatically when connected. Share your invite code:'
                    : 'Share this invite link on WhatsApp so members can join & confirm their contact channel:',
              ),
              const Gap(12),
              SelectableText(
                inviteCode,
                style: Theme.of(dlgCtx).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800, fontFeatures: AppTheme.tabularFigures),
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
                await HazinaExternalLauncher.openWhatsApp(message: shareText);
                if (!dlgCtx.mounted) return;
                Navigator.of(dlgCtx).pop();
                _notify('Invite ready in WhatsApp!');
              },
              icon: const Icon(Icons.chat_rounded, size: 18),
              label: const Text('Send WhatsApp'),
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
    final auth = ref.watch(authControllerProvider);
    // Any member can START a new Chama (becoming its Chair), while EDITING an existing Chama is Chair-only!
    final blockedNonChair = _isEditMode && !(auth.activeMembership?.isChair ?? false);

    if (blockedNonChair) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chairman Access Only')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Only Chairman accounts can edit an existing Chama.',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
          ),
        ),
      );
    }

    final liveRules = _isEditMode
        ? (ref.watch(groupRulesStreamProvider(widget.groupId!)).value ?? const <RulePotItem>[])
        : const <RulePotItem>[];
    final liveMembers = _isEditMode
        ? (ref.watch(groupMembersStreamProvider(widget.groupId!)).value ?? const <MemberItem>[])
        : const <MemberItem>[];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditMode ? 'Chama Rules & Settings' : 'Set Up Your Chama',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            Text(
              'CHAIRMAN VIEW',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: SyncStatusBadge(status: 'synced'),
          ),
        ],
      ),
      body: _loadingDetails
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
              children: [
                // 1. Chama Identity (Clean & Blank by default)
                HazinaFadeSlide(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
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
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Chama Name',
                              hintText: 'Enter your group or Chama name',
                            ),
                          ),
                          const Gap(12),
                          TextField(
                            controller: _descCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'About / Motto / Slang (optional)',
                              hintText: 'Short explanation, motto, or what brings you together',
                            ),
                          ),
                          const Gap(14),
                          Divider(height: 1, color: colorScheme.outlineVariant),
                          const Gap(14),
                          Text(
                            'M-Pesa Collection Point',
                            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Gap(4),
                          Text(
                            'Single number where members send contributions (e.g. Treasurer Send Money, Pochi, Till, or Paybill).',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(10),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _collectionChannelType,
                            decoration: const InputDecoration(labelText: 'Collection Method'),
                            items: const [
                              DropdownMenuItem(
                                value: 'SEND_MONEY',
                                child: Text('Send Money (Treasurer Phone — Quickest)'),
                              ),
                              DropdownMenuItem(value: 'POCHI', child: Text('Pochi la Biashara')),
                              DropdownMenuItem(value: 'TILL', child: Text('Buy Goods Till')),
                              DropdownMenuItem(value: 'PAYBILL', child: Text('M-Pesa Paybill')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _collectionChannelType = v);
                            },
                          ),
                          const Gap(10),
                          TextField(
                            controller: _collectionNumberCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.phone_android_rounded, size: 18),
                              labelText: switch (_collectionChannelType) {
                                'TILL' => 'Buy Goods Till Number',
                                'PAYBILL' => 'Paybill Business Number',
                                _ => 'Treasurer M-Pesa Phone Number',
                              },
                              hintText:
                                  _collectionChannelType == 'SEND_MONEY' ||
                                      _collectionChannelType == 'POCHI'
                                  ? '0712 345 678'
                                  : 'e.g. 522522',
                            ),
                          ),
                          if (_collectionChannelType == 'PAYBILL') ...[
                            const Gap(10),
                            TextField(
                              controller: _collectionAccountRefCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Paybill Account Number / Ref',
                                hintText: 'e.g. CHAMA01 or Member Name',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(16),

                // 2. Contributions & Unlimited Period Schedule
                HazinaFadeSlide(
                  index: 1,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '2. Contributions & Schedule',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Gap(4),
                          Text(
                            'Define your own contribution terms, or tap a starter idea to customize.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(10),

                          // Generic optional starter ideas (never hardcoded to one family!)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final (label, isMgr, isMand) in _genericTemplates)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ActionChip(
                                      label: Text('+ $label'),
                                      onPressed: () =>
                                          _applyGenericSuggestion(label, isMgr, isMand),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Gap(12),

                          // Already added rules in this Chama
                          if (_isEditMode && liveRules.isNotEmpty) ...[
                            for (final r in liveRules)
                              _SavedRuleTile(
                                title: r.name,
                                subtitle:
                                    '${formatKes(r.amount)} · ${r.displayFrequency} · '
                                    '${r.isMandatory ? 'Mandatory' : 'Optional Opt-In'}'
                                    '${r.isMerryGoRound ? ' · Merry-Go-Round' : ''}',
                                trailing: !r.isMandatory
                                    ? Switch(
                                        value: r.isOptInLocked,
                                        onChanged: (locked) => unawaited(
                                          ref
                                              .read(chamaSetupRepositoryProvider)
                                              .updateRule(
                                                groupId: widget.groupId!,
                                                ruleId: r.id,
                                                isOptInLocked: locked,
                                              ),
                                        ),
                                      )
                                    : null,
                              ),
                            const Gap(8),
                          ] else if (_addedRules.isNotEmpty) ...[
                            for (var i = 0; i < _addedRules.length; i++)
                              _SavedRuleTile(
                                title: _addedRules[i].name,
                                subtitle:
                                    '${formatKes(_addedRules[i].amount)} · '
                                    '${_addedRules[i].displayCadence} · '
                                    '${_addedRules[i].isMandatory ? 'Mandatory' : 'Optional Opt-In'}'
                                    '${_addedRules[i].isMerryGoRound ? ' · Merry-Go-Round' : ''}',
                                trailing: IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () => setState(() => _addedRules.removeAt(i)),
                                ),
                              ),
                            const Gap(8),
                          ],

                          // Inline Rule Definition
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _ruleNameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Contribution Name',
                                    hintText: 'e.g. Monthly Shares',
                                  ),
                                ),
                              ),
                              const Gap(10),
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _ruleAmtCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Amount (KES)',
                                    hintText: '1000',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(14),

                          Text(
                            'Period cadence',
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final (code, label) in _cadenceOptions)
                                _StitchSelectPill(
                                  label: label,
                                  selected: _selectedFrequency == code,
                                  onTap: () => setState(() => _selectedFrequency = code),
                                ),
                            ],
                          ),

                          // Smooth Custom Unlimited Cadence Builder (High Contrast in Light & Dark Mode)
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            child: _selectedFrequency == 'CUSTOM'
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceContainer,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: colorScheme.outlineVariant),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Custom Schedule Pattern',
                                            style: textTheme.labelMedium?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          const Gap(12),
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: 84,
                                                child: TextField(
                                                  controller: _customCountCtrl,
                                                  keyboardType: TextInputType.number,
                                                  decoration: InputDecoration(
                                                    labelText: 'Count',
                                                    fillColor: colorScheme.surfaceContainerLowest,
                                                  ),
                                                ),
                                              ),
                                              const Gap(10),
                                              Expanded(
                                                child: DropdownButtonFormField<String>(
                                                  isExpanded: true,
                                                  initialValue: _customUnit,
                                                  decoration: InputDecoration(
                                                    labelText: 'Repeat Pattern',
                                                    fillColor: colorScheme.surfaceContainerLowest,
                                                  ),
                                                  items: const [
                                                    DropdownMenuItem(
                                                      value: 'DAYS',
                                                      child: Text('Every N Days'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'WEEKS',
                                                      child: Text('Every N Weeks'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'MONTHS',
                                                      child: Text('Every N Months'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'YEARS',
                                                      child: Text('Every N Years'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'TIMES_PER_WEEK',
                                                      child: Text('Times per Week'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'TIMES_PER_MONTH',
                                                      child: Text('Times per Month'),
                                                    ),
                                                    DropdownMenuItem(
                                                      value: 'TIMES_PER_YEAR',
                                                      child: Text('Times per Year'),
                                                    ),
                                                  ],
                                                  onChanged: (v) {
                                                    if (v != null) {
                                                      setState(() => _customUnit = v);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Gap(12),
                                          TextField(
                                            controller: _customLabelCtrl,
                                            decoration: InputDecoration(
                                              labelText: 'Custom Schedule Name (optional)',
                                              hintText: 'e.g. Every Market Friday / End of Harvest',
                                              fillColor: colorScheme.surfaceContainerLowest,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),

                          const Gap(14),
                          Divider(height: 1, color: colorScheme.outlineVariant),
                          const Gap(12),
                          Text(
                            'Participation rule',
                            style: textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(8),
                          Row(
                            children: [
                              Expanded(
                                child: _StitchSelectPill(
                                  label: 'Mandatory',
                                  selected: _ruleIsMandatory,
                                  onTap: () => setState(() => _ruleIsMandatory = true),
                                ),
                              ),
                              const Gap(8),
                              Expanded(
                                child: _StitchSelectPill(
                                  label: 'Optional Opt-In',
                                  selected: !_ruleIsMandatory,
                                  onTap: () => setState(() => _ruleIsMandatory = false),
                                ),
                              ),
                            ],
                          ),
                          const Gap(10),
                          SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Merry-Go-Round (Take Turns Receiving)',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            subtitle: const Text(
                              'Each round, one member (or group event) receives the collected pot',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: _ruleIsMerryGoRound,
                            onChanged: (v) => setState(() => _ruleIsMerryGoRound = v),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: _ruleIsMerryGoRound
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: _occasionCtrl,
                                                decoration: const InputDecoration(
                                                  labelText: 'Group Event / Cause Turn (optional)',
                                                  hintText:
                                                      'e.g. End-of-Year Party or Welfare Drive',
                                                ),
                                              ),
                                            ),
                                            const Gap(8),
                                            OutlinedButton(
                                              onPressed: () {
                                                final t = _occasionCtrl.text.trim();
                                                if (t.length < 2) return;
                                                setState(() {
                                                  _inlineOccasions.add(
                                                    DraftOccasionItem(occasionTitle: t),
                                                  );
                                                  _occasionCtrl.clear();
                                                });
                                              },
                                              child: const Text('Add Turn'),
                                            ),
                                          ],
                                        ),
                                        if (_inlineOccasions.isNotEmpty) ...[
                                          const Gap(8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: [
                                              for (var i = 0; i < _inlineOccasions.length; i++)
                                                InputChip(
                                                  label: Text(_inlineOccasions[i].occasionTitle),
                                                  onDeleted: () =>
                                                      setState(() => _inlineOccasions.removeAt(i)),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Grace period & automatic late fine (optional)',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            subtitle: const Text(
                              'Set a due day, grace window, and KES penalty per unpaid hand',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: _ruleHasGraceFine,
                            onChanged: (v) => setState(() => _ruleHasGraceFine = v),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: _ruleHasGraceFine
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _dueDayCtrl,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              labelText: 'Due Day (1-31)',
                                              hintText: '5',
                                            ),
                                          ),
                                        ),
                                        const Gap(8),
                                        Expanded(
                                          child: TextField(
                                            controller: _graceDaysCtrl,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              labelText: 'Grace Days',
                                              hintText: '3',
                                            ),
                                          ),
                                        ),
                                        const Gap(8),
                                        Expanded(
                                          child: TextField(
                                            controller: _lateFineCtrl,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              labelText: 'Late Fine (KES)',
                                              hintText: '200',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const Gap(12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: _saving ? null : () => unawaited(_commitInlineRule()),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(
                                _isEditMode
                                    ? 'Save New Contribution'
                                    : 'Add & Define Another Contribution',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(16),

                // 3. Offer Loans (Exact Stitch SetUpYourChama.html with smooth AnimatedSize)
                HazinaFadeSlide(
                  index: 2,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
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
                                      '3. Offer Loans',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const Gap(2),
                                    Text(
                                      'Let members borrow from group savings.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _enableLoans,
                                onChanged: (val) => setState(() => _enableLoans = val),
                              ),
                            ],
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: _enableLoans
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 14),
                                    child: Column(
                                      children: [
                                        Divider(height: 1, color: colorScheme.outlineVariant),
                                        const Gap(14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: _interestCtrl,
                                                keyboardType: TextInputType.number,
                                                decoration: const InputDecoration(
                                                  labelText: 'Interest Rate (%)',
                                                ),
                                              ),
                                            ),
                                            const Gap(10),
                                            Expanded(
                                              child: TextField(
                                                controller: _maxLoanCapCtrl,
                                                keyboardType: TextInputType.number,
                                                decoration: const InputDecoration(
                                                  labelText: 'Max Loan (KES)',
                                                  hintText: 'Optional cap',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Gap(10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: DropdownButtonFormField<String>(
                                                isExpanded: true,
                                                initialValue: _interestType,
                                                decoration: const InputDecoration(
                                                  labelText: 'Interest Type',
                                                ),
                                                items: const [
                                                  DropdownMenuItem(
                                                    value: 'FLAT',
                                                    child: Text('Flat Rate'),
                                                  ),
                                                  DropdownMenuItem(
                                                    value: 'REDUCING_BALANCE',
                                                    child: Text('Reducing'),
                                                  ),
                                                ],
                                                onChanged: (v) {
                                                  if (v != null) {
                                                    setState(() => _interestType = v);
                                                  }
                                                },
                                              ),
                                            ),
                                            const Gap(10),
                                            Expanded(
                                              child: TextField(
                                                controller: _multiplierCtrl,
                                                keyboardType: TextInputType.number,
                                                decoration: const InputDecoration(
                                                  labelText: 'Savings Multiplier (x)',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(16),

                // 4. Members & Segregated Roles + Invite Link (Exact Stitch SetUpYourChama.html)
                HazinaFadeSlide(
                  index: 3,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '4. Members & Roles',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Gap(2),
                          Text(
                            'Add Kenyan phone numbers now or invite later; accounts auto-link on sign-up.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _memberNameCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Name (optional)',
                                    hintText: 'Member name',
                                  ),
                                ),
                              ),
                              const Gap(8),
                              Expanded(
                                child: TextField(
                                  controller: _memberPhoneCtrl,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.call_outlined, size: 18),
                                    labelText: 'Kenyan Phone',
                                    hintText: '0712 345 678',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Gap(10),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedRoleOption,
                                  decoration: const InputDecoration(labelText: 'Role'),
                                  items: [
                                    for (final r in _roleOptions)
                                      DropdownMenuItem(value: r, child: Text(r)),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) setState(() => _selectedRoleOption = v);
                                  },
                                ),
                              ),
                              const Gap(8),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: colorScheme.surfaceContainerHigh,
                                ),
                                onPressed: _saving ? null : () => unawaited(_commitInlineMember()),
                                child: const Text('Add'),
                              ),
                            ],
                          ),
                          if (_isEditMode && liveMembers.isNotEmpty) ...[
                            const Gap(12),
                            Divider(height: 1, color: colorScheme.outlineVariant),
                            const Gap(10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final m in liveMembers)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surfaceContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${m.fullName} · ${m.role}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ] else if (_addedMembers.isNotEmpty) ...[
                            const Gap(12),
                            Divider(height: 1, color: colorScheme.outlineVariant),
                            const Gap(10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (var i = 0; i < _addedMembers.length; i++)
                                  InputChip(
                                    backgroundColor: colorScheme.surfaceContainer,
                                    label: Text(
                                      '${_addedMembers[i].fullName} · ${_addedMembers[i].displayRole}',
                                    ),
                                    onDeleted: () => setState(() => _addedMembers.removeAt(i)),
                                  ),
                              ],
                            ),
                          ],
                          const Gap(14),
                          Container(
                            padding: const EdgeInsets.all(14),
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
                                        'Invite Link',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _isEditMode && _inviteCode.isNotEmpty
                                            ? 'hazina.app/join/$_inviteCode'
                                            : 'Generated automatically when you save',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.primary,
                                          fontFeatures: AppTheme.tabularFigures,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_isEditMode && _inviteCode.isNotEmpty)
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: colorScheme.surfaceContainerLowest,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    onPressed: () async {
                                      final msg = HazinaExternalLauncher.buildInviteMessage(
                                        chamaName: _nameCtrl.text.trim().isNotEmpty
                                            ? _nameCtrl.text.trim()
                                            : 'our Chama',
                                        inviteCode: _inviteCode,
                                      );
                                      await HazinaExternalLauncher.openWhatsApp(message: msg);
                                      _notify('Invite ready in WhatsApp!');
                                    },
                                    icon: const Icon(Icons.chat_rounded, size: 15),
                                    label: const Text('WhatsApp'),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Gap(22),

                // Primary Stadium Save Button (Exact Stitch SetUpYourChama.html)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : () => unawaited(_saveForm()),
                    child: Text(_saving ? 'Saving Chama...' : 'Save Chama Setup'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _StitchSelectPill extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? colorScheme.primary : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: selected ? colorScheme.primary : colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedRuleTile extends StatelessWidget {
  const new({required this.title, required this.subtitle, this.trailing});

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
