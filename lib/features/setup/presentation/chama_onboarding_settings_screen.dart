import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/shared/widgets/hazina_branding.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Intuitive, guided 4-Step Chama Setup Wizard (Create Mode) & 4-Tab Settings Editor (Edit Mode):
/// - Step 1: Chama Identity & M-Pesa Collection Point
/// - Step 2: Contribution Pots (every added pot appears IMMEDIATELY right below where you add it!)
/// - Step 3: Loans & Starting Members (added members appear right below the Add button!)
/// - Step 4: Clean Visual Review & 1-Tap Launch + WhatsApp Invite
class ChamaOnboardingSettingsScreen extends ConsumerStatefulWidget {
  const new({this.groupId, super.key});

  /// Null when creating a brand-new Chama; non-null when editing an existing Chama on demand.
  final String? groupId;

  @override
  ConsumerState<ChamaOnboardingSettingsScreen> createState() =>
      _ChamaOnboardingSettingsScreenState();
}

class _ChamaOnboardingSettingsScreenState extends ConsumerState<ChamaOnboardingSettingsScreen> {
  int _stepIndex = 0;

  // Step 1: Chama Identity & M-Pesa Collection Point
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _collectionChannelType = 'SEND_MONEY';
  final _collectionNumberCtrl = TextEditingController();
  final _collectionAccountRefCtrl = TextEditingController();

  // Step 2: Contribution Pots Builder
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

  // Step 3: Loans & Members
  final _interestCtrl = TextEditingController(text: '10');
  final _maxLoanCapCtrl = TextEditingController();
  final _multiplierCtrl = TextEditingController(text: '3');
  bool _enableLoans = false;
  String _interestType = 'FLAT';

  final _memberNameCtrl = TextEditingController();
  final _memberPhoneCtrl = TextEditingController();
  String _selectedRoleOption = 'Member';
  final List<DraftMemberInput> _addedMembers = [];

  String _inviteCode = '';
  bool _loadingDetails = false;
  bool _saving = false;

  bool get _isEditMode => widget.groupId != null;

  static const _stepTitles = [
    'Chama Identity',
    'Contribution Pots',
    'Loans & Members',
    'Review & Create',
  ];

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

  void _notify(String title, {String? subtitle, bool isError = false}) {
    if (!mounted) return;
    HazinaIslandNotification.show(context, title: title, subtitle: subtitle, isError: isError);
  }

  void _applyGenericSuggestion(String suggestedTitle, bool isMgr, bool isMandatory) {
    setState(() {
      _ruleNameCtrl.text = suggestedTitle;
      _ruleIsMerryGoRound = isMgr;
      _ruleIsMandatory = isMandatory;
    });
  }

  DraftRuleInput? _buildCurrentInlineRule() {
    final rawName = _ruleNameCtrl.text.trim();
    final sanitizedAmount = sanitizeMoneyInput(_ruleAmtCtrl.text);
    if (rawName.isEmpty && sanitizedAmount == '0.00') return null;
    if (sanitizedAmount == '0.00') return null;

    final effectiveName = rawName.isNotEmpty ? rawName : 'Regular Contribution';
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
      _notify('Enter a contribution amount (and name) first', isError: true);
      return;
    }

    if (_isEditMode) {
      setState(() => _saving = true);
      try {
        await ref
            .read(chamaSetupRepositoryProvider)
            .addContributionRule(groupId: widget.groupId!, rule: draft);
        _clearInlineRuleFields();
        _notify('Added "${draft.name}"', subtitle: draft.displayCadence);
      } on Object catch (e) {
        _notify(
          ChamaSetupRepository.extractError(e, 'Could not add contribution pot'),
          isError: true,
        );
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    } else {
      setState(() {
        _addedRules.add(draft);
        _clearInlineRuleFields();
      });
      _notify(
        'Added "${draft.name}"',
        subtitle: '${formatKes(draft.amount)} · ${draft.displayCadence}',
      );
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
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9) return null;
    final rawName = _memberNameCtrl.text.trim();
    final fallbackName = 'Member ${digits.substring(digits.length - 4)}';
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
    if (member == null) {
      _notify('Enter a valid Kenyan phone number (e.g. 0712 345 678)', isError: true);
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
        _notify('Added ${member.fullName}', subtitle: member.displayRole);
      } on Object catch (e) {
        _notify(ChamaSetupRepository.extractError(e, 'Could not add member'), isError: true);
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    } else {
      setState(() {
        _addedMembers.add(member);
        _memberNameCtrl.clear();
        _memberPhoneCtrl.clear();
      });
      _notify('Added ${member.fullName}', subtitle: member.displayRole);
    }
  }

  void _nextStep() {
    if (_stepIndex == 0) {
      if (_nameCtrl.text.trim().length < 2) {
        _notify('Enter your Chama name to continue', isError: true);
        return;
      }
    } else if (_stepIndex == 1) {
      // Auto-capture any filled inline pot so the user never loses what they typed!
      final inline = _buildCurrentInlineRule();
      if (_ruleNameCtrl.text.trim().isNotEmpty && inline == null) {
        _notify('Enter the KES amount for "${_ruleNameCtrl.text.trim()}"', isError: true);
        return;
      }
      if (inline != null) {
        _addedRules.add(inline);
        _clearInlineRuleFields();
      }
    } else if (_stepIndex == 2) {
      final inlineMem = _buildCurrentInlineMember();
      if (inlineMem != null) {
        _addedMembers.add(inlineMem);
        _memberNameCtrl.clear();
        _memberPhoneCtrl.clear();
      }
    }
    setState(() => _stepIndex = (_stepIndex + 1).clamp(0, 3));
  }

  Future<void> _saveForm() async {
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      _notify('Enter your Chama name first', isError: true);
      setState(() => _stepIndex = 0);
      return;
    }

    final pendingInlineRule = _buildCurrentInlineRule();
    final rulesToSave = <DraftRuleInput>[..._addedRules, ?pendingInlineRule];
    final pendingInlineMember = _buildCurrentInlineMember();
    final membersToSave = <DraftMemberInput>[..._addedMembers, ?pendingInlineMember];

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
        if (pendingInlineMember != null) {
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
        _notify('Chama settings saved!');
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
        await _showCreatedDialog(
          name,
          code,
          offlineQueued: offlineQueued,
          invitedMembers: membersToSave,
        );
        if (!mounted) return;
        Navigator.of(context).pop();
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not save Chama setup'), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showCreatedDialog(
    String chamaName,
    String inviteCode, {
    required bool offlineQueued,
    List<DraftMemberInput> invitedMembers = const [],
  }) async {
    final shareText = HazinaExternalLauncher.buildInviteMessage(
      chamaName: chamaName,
      inviteCode: inviteCode,
    );
    final sentPhones = <String>{};
    await showDialog<void>(
      context: context,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (dlgCtx, setDlgState) {
            final scheme = Theme.of(dlgCtx).colorScheme;
            return AlertDialog(
              title: Text('$chamaName is Ready!'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offlineQueued
                          ? 'Saved offline — make sure your phone is connected to the Hazina server to sync automatically.'
                          : 'Your Chama is live! WhatsApp requires you to tap Send from your phone so no paid Business API is needed:',
                    ),
                    const Gap(12),
                    SelectableText(
                      inviteCode,
                      style: Theme.of(dlgCtx).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const Gap(4),
                    SelectableText(
                      'https://edwinmambo.github.io/hazina-web/join/$inviteCode',
                      style: Theme.of(dlgCtx).textTheme.bodySmall?.copyWith(color: scheme.primary),
                    ),
                    if (invitedMembers.isNotEmpty) ...[
                      const Gap(14),
                      Text(
                        'Send 1-Tap WhatsApp Invites',
                        style: Theme.of(dlgCtx).textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const Gap(6),
                      ...invitedMembers.map((m) {
                        final isSent = sentPhones.contains(m.phone);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.fullName,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(dlgCtx).textTheme.bodyMedium
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      m.phone,
                                      style: Theme.of(dlgCtx).textTheme.bodySmall
                                          ?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.tonalIcon(
                                onPressed: () async {
                                  final personalMsg = HazinaExternalLauncher.buildInviteMessage(
                                    chamaName: chamaName,
                                    inviteCode: inviteCode,
                                    recipientName: m.fullName,
                                  );
                                  await HazinaExternalLauncher.openWhatsApp(
                                    message: personalMsg,
                                    kenyanPhone: m.phone,
                                  );
                                  setDlgState(() => sentPhones.add(m.phone));
                                },
                                icon: Icon(
                                  isSent ? Icons.check_rounded : Icons.chat_rounded,
                                  size: 16,
                                ),
                                label: Text(isSent ? 'Sent' : 'Send'),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () async {
                    await HazinaExternalLauncher.openWhatsApp(message: shareText);
                  },
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share to Group'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dlgCtx).pop(),
                  child: const Text('Open Chama'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final auth = ref.watch(authControllerProvider);

    // Any member can create a new Chama; editing an existing Chama is Chair-only.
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

    final stepProgress = (_stepIndex + 1) / 4;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditMode ? 'Chama Settings' : 'Set Up Your Chama',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              _isEditMode
                  ? _nameCtrl.text.isEmpty
                        ? 'CHAIRMAN SETTINGS'
                        : _nameCtrl.text
                  : 'Step ${_stepIndex + 1} of 4 · ${_stepTitles[_stepIndex]}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_isEditMode ? 54 : 6),
          child: _isEditMode
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Basics')),
                        ButtonSegment(value: 1, label: Text('Pots')),
                        ButtonSegment(value: 2, label: Text('Loans')),
                        ButtonSegment(value: 3, label: Text('Members')),
                      ],
                      selected: {_stepIndex},
                      onSelectionChanged: (sel) => setState(() => _stepIndex = sel.first),
                    ),
                  ),
                )
              : LinearProgressIndicator(
                  value: stepProgress,
                  minHeight: 4,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
        ),
      ),
      body: _loadingDetails
          ? const Center(child: CircularProgressIndicator())
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              child: ListView(
                key: ValueKey('step_$_stepIndex'),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
                children: [
                  if (_stepIndex == 0) _buildIdentityStep(colorScheme, textTheme),
                  if (_stepIndex == 1) _buildPotsStep(colorScheme, textTheme, liveRules),
                  if (_stepIndex == 2 && _isEditMode)
                    _buildLoansCard(colorScheme, textTheme)
                  else if (_stepIndex == 2)
                    Column(
                      children: [
                        _buildLoansCard(colorScheme, textTheme),
                        const Gap(16),
                        _buildMembersCard(colorScheme, textTheme, liveMembers),
                      ],
                    ),
                  if (_stepIndex == 3 && _isEditMode)
                    _buildMembersCard(colorScheme, textTheme, liveMembers)
                  else if (_stepIndex == 3)
                    _buildReviewStep(colorScheme, textTheme),
                ],
              ),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
            child: _isEditMode
                ? SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : () => unawaited(_saveForm()),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(_saving ? 'Saving...' : 'Save Chama Changes'),
                    ),
                  )
                : Row(
                    children: [
                      if (_stepIndex > 0) ...[
                        SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: _saving ? null : () => setState(() => _stepIndex--),
                            child: const Text('Back'),
                          ),
                        ),
                        const Gap(12),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: FilledButton.icon(
                            onPressed: _saving
                                ? null
                                : (_stepIndex < 3 ? _nextStep : () => unawaited(_saveForm())),
                            icon: Icon(
                              _stepIndex < 3
                                  ? Icons.arrow_forward_rounded
                                  : Icons.rocket_launch_rounded,
                              size: 19,
                            ),
                            label: Text(
                              _saving
                                  ? 'Creating Chama...'
                                  : (_stepIndex < 3 ? 'Continue' : 'Create Chama'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityStep(ColorScheme colorScheme, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Give your Chama a name & collection point',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Gap(4),
        Text(
          'You can change any of these details later from the Chair tab.',
          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const Gap(18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Chama Name',
                    hintText: 'e.g. Kilimani Builders or Family Circle',
                  ),
                ),
                const Gap(12),
                TextField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'About / Motto / Slang (optional)',
                    hintText: 'Short explanation or what brings your group together',
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.phone_android_rounded, size: 20, color: colorScheme.primary),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        'M-Pesa Collection Point',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const Gap(4),
                Text(
                  'Where members send contributions (Treasurer phone, Pochi, Till, or Paybill).',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const Gap(14),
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
                const Gap(12),
                TextField(
                  controller: _collectionNumberCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.call_outlined, size: 18),
                    labelText: switch (_collectionChannelType) {
                      'TILL' => 'Buy Goods Till Number',
                      'PAYBILL' => 'Paybill Business Number',
                      _ => 'Treasurer M-Pesa Phone Number',
                    },
                    hintText:
                        _collectionChannelType == 'SEND_MONEY' || _collectionChannelType == 'POCHI'
                        ? '0712 345 678'
                        : 'e.g. 522522',
                  ),
                ),
                if (_collectionChannelType == 'PAYBILL') ...[
                  const Gap(12),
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
      ],
    );
  }

  Widget _buildPotsStep(ColorScheme colorScheme, TextTheme textTheme, List<RulePotItem> liveRules) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Define your contribution pots',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Gap(4),
        Text(
          'Tap a quick idea or define your own terms. Added pots appear right below the button.',
          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const Gap(14),

        // Quick generic starter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (label, isMgr, isMand) in _genericTemplates)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text('+ $label'),
                    onPressed: () => _applyGenericSuggestion(label, isMgr, isMand),
                  ),
                ),
            ],
          ),
        ),
        const Gap(14),

        // Inline Pot Composer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _ruleNameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Pot Name',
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
                  'How often?',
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
                                          if (v != null) setState(() => _customUnit = v);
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
                                    hintText: 'e.g. Every Market Friday',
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
                const Gap(8),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Merry-Go-Round (Take Turns Receiving)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'Members take turns receiving the collected pot each round',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _ruleIsMerryGoRound,
                  onChanged: (v) => setState(() => _ruleIsMerryGoRound = v),
                ),
                if (_ruleIsMerryGoRound) ...[
                  const Gap(6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _occasionCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Group Event / Cause Turn (optional)',
                            hintText: 'e.g. End-of-Year Party',
                          ),
                        ),
                      ),
                      const Gap(8),
                      OutlinedButton(
                        onPressed: () {
                          final t = _occasionCtrl.text.trim();
                          if (t.length < 2) return;
                          setState(() {
                            _inlineOccasions.add(DraftOccasionItem(occasionTitle: t));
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
                            onDeleted: () => setState(() => _inlineOccasions.removeAt(i)),
                          ),
                      ],
                    ),
                  ],
                ],
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Grace period & automatic late fine (optional)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  value: _ruleHasGraceFine,
                  onChanged: (v) => setState(() => _ruleHasGraceFine = v),
                ),
                if (_ruleHasGraceFine) ...[
                  const Gap(6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _dueDayCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Due Day'),
                        ),
                      ),
                      const Gap(8),
                      Expanded(
                        child: TextField(
                          controller: _graceDaysCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Grace Days'),
                        ),
                      ),
                      const Gap(8),
                      Expanded(
                        child: TextField(
                          controller: _lateFineCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Fine (KES)'),
                        ),
                      ),
                    ],
                  ),
                ],
                const Gap(14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.tonalIcon(
                    onPressed: _saving ? null : () => unawaited(_commitInlineRule()),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                    label: Text(_isEditMode ? 'Save New Contribution Pot' : 'Add Contribution Pot'),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Added Contribution Pots appear IMMEDIATELY RIGHT BELOW the button!
        if (!_isEditMode && _addedRules.isNotEmpty) ...[
          const Gap(18),
          Text(
            'Added Contribution Pots (${_addedRules.length})',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Gap(8),
          for (var i = 0; i < _addedRules.length; i++)
            HazinaFadeSlide(
              key: ValueKey('pot_${_addedRules[i].name}_$i'),
              child: _SavedRuleTile(
                title: _addedRules[i].name,
                subtitle:
                    '${formatKes(_addedRules[i].amount)} · ${_addedRules[i].displayCadence} · '
                    '${_addedRules[i].isMandatory ? 'Mandatory' : 'Optional'}'
                    '${_addedRules[i].isMerryGoRound ? ' · Merry-Go-Round' : ''}',
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error, size: 20),
                  onPressed: () => setState(() => _addedRules.removeAt(i)),
                ),
              ),
            ),
        ] else if (_isEditMode && liveRules.isNotEmpty) ...[
          const Gap(18),
          Text(
            'Active Chama Pots (${liveRules.length})',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Gap(8),
          for (final r in liveRules)
            _SavedRuleTile(
              title: r.name,
              subtitle:
                  '${formatKes(r.amount)} · ${r.displayFrequency} · '
                  '${r.isMandatory ? 'Mandatory' : 'Optional'}',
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
        ],
      ],
    );
  }

  Widget _buildLoansCard(ColorScheme colorScheme, TextTheme textTheme) {
    return Card(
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
                        'Offer Chama Loans',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const Gap(2),
                      Text(
                        'Allow members to borrow from group savings.',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Switch(value: _enableLoans, onChanged: (val) => setState(() => _enableLoans = val)),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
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
                                  decoration: const InputDecoration(labelText: 'Interest (%)'),
                                ),
                              ),
                              const Gap(10),
                              Expanded(
                                child: TextField(
                                  controller: _maxLoanCapCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Max Loan (KES)',
                                    hintText: 'Optional',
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
                              const Gap(10),
                              Expanded(
                                child: TextField(
                                  controller: _multiplierCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'Savings Cap (x)'),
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
    );
  }

  Widget _buildMembersCard(
    ColorScheme colorScheme,
    TextTheme textTheme,
    List<MemberItem> liveMembers,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Members (optional)',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Gap(4),
            Text(
              'Pre-add members by phone now, or share a WhatsApp invite link right after creation.',
              style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const Gap(14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _memberNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Brian'),
                  ),
                ),
                const Gap(8),
                Expanded(
                  child: TextField(
                    controller: _memberPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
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
                      for (final r in _roleOptions) DropdownMenuItem(value: r, child: Text(r)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedRoleOption = v);
                    },
                  ),
                ),
                const Gap(8),
                FilledButton.tonal(
                  onPressed: _saving ? null : () => unawaited(_commitInlineMember()),
                  child: const Text('+ Add'),
                ),
              ],
            ),
            // Added members appear IMMEDIATELY RIGHT BELOW the button!
            if (!_isEditMode && _addedMembers.isNotEmpty) ...[
              const Gap(14),
              Text(
                'Added Members (${_addedMembers.length})',
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Gap(8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < _addedMembers.length; i++)
                    InputChip(
                      backgroundColor: colorScheme.surfaceContainer,
                      label: Text('${_addedMembers[i].fullName} · ${_addedMembers[i].displayRole}'),
                      onDeleted: () => setState(() => _addedMembers.removeAt(i)),
                    ),
                ],
              ),
            ] else if (_isEditMode && liveMembers.isNotEmpty) ...[
              const Gap(14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in liveMembers) Chip(label: Text('${m.fullName} · ${m.role}')),
                ],
              ),
            ],
            if (_isEditMode && _inviteCode.isNotEmpty) ...[
              const Gap(14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final msg = HazinaExternalLauncher.buildInviteMessage(
                      chamaName: _nameCtrl.text.trim(),
                      inviteCode: _inviteCode,
                    );
                    await HazinaExternalLauncher.openWhatsApp(message: msg);
                    _notify('Invite ready in WhatsApp!');
                  },
                  icon: const Icon(Icons.chat_rounded, size: 17),
                  label: Text('Share Invite Code ($_inviteCode) on WhatsApp'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewStep(ColorScheme colorScheme, TextTheme textTheme) {
    final channelLabel = switch (_collectionChannelType) {
      'POCHI' => 'Pochi la Biashara',
      'TILL' => 'Buy Goods Till',
      'PAYBILL' => 'M-Pesa Paybill',
      _ => 'M-Pesa Send Money',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review your new Chama',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Gap(4),
        Text(
          'Everything looks good? Tap Create Chama below to launch immediately.',
          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const Gap(16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const HazinaLogoMark(size: 44),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameCtrl.text.trim(),
                            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (_descCtrl.text.trim().isNotEmpty)
                            Text(
                              _descCtrl.text.trim(),
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _stepIndex = 0),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _reviewLine(
                  'Collection Channel',
                  _collectionNumberCtrl.text.trim().isEmpty
                      ? '$channelLabel (can add number later)'
                      : '$channelLabel · ${_collectionNumberCtrl.text.trim()}',
                ),
                const Gap(8),
                _reviewLine(
                  'Chama Loans',
                  _enableLoans ? 'Enabled (${_interestCtrl.text}% $_interestType)' : 'Savings Only',
                ),
                const Gap(8),
                _reviewLine(
                  'Starting Members',
                  'You (Chair)${_addedMembers.isNotEmpty ? ' + ${_addedMembers.length} pre-added' : ''}',
                ),
              ],
            ),
          ),
        ),
        const Gap(14),
        Card(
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
                        'Contribution Pots (${_addedRules.length})',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _stepIndex = 1),
                      child: const Text('Edit Pots'),
                    ),
                  ],
                ),
                if (_addedRules.isEmpty)
                  Text(
                    'No pots added yet — you can still create the Chama now and add pots later.',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  )
                else
                  for (final r in _addedRules)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _SavedRuleTile(
                        title: r.name,
                        subtitle:
                            '${formatKes(r.amount)} · ${r.displayCadence} · '
                            '${r.isMandatory ? 'Mandatory' : 'Optional'}',
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const Gap(12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
      ],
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
