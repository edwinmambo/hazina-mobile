import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/theme/app_theme.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:flutter_starter/shared/widgets/hazina_motion.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Translated directly from Stitch `SelfPromptContribute.html`, with progressive
/// loan request & Treasurer offline cash recording below when applicable.
class QuickActionsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends ConsumerState<QuickActionsScreen> {
  final _mpesaAmtCtrl = TextEditingController(text: '1000');
  final _loanAmtCtrl = TextEditingController(text: '15000');
  final _loanTermCtrl = TextEditingController(text: '3');
  final _loanPurposeCtrl = TextEditingController();

  final _cashAmtCtrl = TextEditingController(text: '1000');
  final _cashRefCtrl = TextEditingController();
  String? _selectedRuleId;
  String? _selectedCashRuleId;
  String? _selectedMemberId;
  String _selectedMethod = 'CASH';
  bool _showLoanForm = false;
  bool _showTreasurerForm = false;
  bool _busy = false;

  @override
  void dispose() {
    _mpesaAmtCtrl.dispose();
    _loanAmtCtrl.dispose();
    _loanTermCtrl.dispose();
    _loanPurposeCtrl.dispose();
    _cashAmtCtrl.dispose();
    _cashRefCtrl.dispose();
    super.dispose();
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectPotOption(RulePotItem? rule, {bool isCustom = false}) {
    setState(() {
      if (isCustom) {
        _selectedRuleId = 'CUSTOM';
        _mpesaAmtCtrl.clear();
      } else if (rule != null) {
        _selectedRuleId = rule.id;
        final parsed = double.tryParse(rule.amount) ?? 1000;
        _mpesaAmtCtrl.text = parsed.toStringAsFixed(0);
      }
    });
  }

  Future<void> _payViaMpesa({
    required String groupId,
    required String membershipId,
    required String memberName,
    RulePotItem? activeRule,
  }) async {
    final cleaned = sanitizeMoneyInput(_mpesaAmtCtrl.text);
    if (cleaned == '0.00') {
      _notify('Enter a valid KES amount to contribute');
      return;
    }

    final category = activeRule == null
        ? 'MONTHLY_DUES'
        : (activeRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');

    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .promptSelfContribution(
            groupId: groupId,
            amount: cleaned,
            ruleId: activeRule?.id,
            category: category,
          );
      _notify(
        activeRule != null
            ? 'M-Pesa payment posted to "${activeRule.name}"!'
            : 'M-Pesa STK payment posted to Chama ledger!',
      );
    } on DioException catch (e) {
      final isOfflineErr =
          e.response == null ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout;
      if (isOfflineErr) {
        await ref
            .read(syncControllerProvider.notifier)
            .queueManualContribution(
              groupId: groupId,
              membershipId: membershipId,
              memberName: memberName,
              amount: cleaned,
              category: category,
              ruleId: activeRule?.id,
              paymentMethod: 'MPESA',
            );
        _notify('Queued offline — will sync automatically when online!');
      } else {
        _notify(ChamaSetupRepository.extractError(e, 'Could not complete M-Pesa prompt'));
      }
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Could not complete M-Pesa prompt'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestLoan(String groupId) async {
    if (_loanPurposeCtrl.text.trim().isEmpty) {
      _notify('Enter loan purpose');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(chamaSetupRepositoryProvider)
          .requestLoan(
            groupId: groupId,
            principalAmount: _loanAmtCtrl.text.trim(),
            termMonths: int.tryParse(_loanTermCtrl.text.trim()) ?? 3,
            purpose: _loanPurposeCtrl.text.trim(),
          );
      _loanPurposeCtrl.clear();
      setState(() => _showLoanForm = false);
      _notify('Loan request submitted for Chair approval');
    } on Object catch (e) {
      _notify(ChamaSetupRepository.extractError(e, 'Loan request failed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logOfflineContribution({
    required String groupId,
    required String memberId,
    required String memberName,
    RulePotItem? cashRule,
  }) async {
    final cleaned = sanitizeMoneyInput(_cashAmtCtrl.text);
    if (cleaned == '0.00') {
      _notify('Enter a valid KES amount');
      return;
    }
    setState(() => _busy = true);
    try {
      final category = cashRule == null
          ? 'MONTHLY_DUES'
          : (cashRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');
      await ref
          .read(syncControllerProvider.notifier)
          .queueManualContribution(
            groupId: groupId,
            membershipId: memberId,
            memberName: memberName,
            amount: cleaned,
            category: category,
            ruleId: cashRule?.id,
            paymentMethod: _selectedMethod,
            externalRef: _cashRefCtrl.text.trim().isEmpty ? null : _cashRefCtrl.text.trim(),
          );
      _cashRefCtrl.clear();
      _notify('Contribution queued in offline outbox & synced when online!');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    if (active == null) {
      return const Center(child: Text('Select or set up a Chama first.'));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final rules = ref.watch(groupRulesStreamProvider(active.groupId)).value ?? const [];
    final participatingRules = rules.where((r) => r.isParticipating).toList();
    final isCustomSelected = _selectedRuleId == 'CUSTOM' || participatingRules.isEmpty;
    final effectiveSelfRule = isCustomSelected
        ? null
        : (participatingRules.where((r) => r.id == _selectedRuleId).firstOrNull ??
              participatingRules.firstOrNull);

    // Sync default initial amount on first render when rules load
    if (_selectedRuleId == null && effectiveSelfRule != null) {
      final amt = (double.tryParse(effectiveSelfRule.amount) ?? 1000).toStringAsFixed(0);
      if (_mpesaAmtCtrl.text == '1000' && amt != '1000') {
        _mpesaAmtCtrl.text = amt;
      }
    }

    final members = ref.watch(groupMembersStreamProvider(active.groupId)).value ?? const [];
    final effectiveMemberId =
        _selectedMemberId != null && members.any((m) => m.id == _selectedMemberId)
        ? _selectedMemberId!
        : (members.isNotEmpty ? members.first.id : active.membershipId);
    final effectiveMemberName = members
        .where((m) => m.id == effectiveMemberId)
        .map((m) => m.fullName)
        .fold<String>(auth.user?.fullName ?? 'Member', (_, el) => el);

    final effectiveCashRule =
        rules.where((r) => r.id == _selectedCashRuleId).firstOrNull ?? rules.firstOrNull;
    final canRecordTreasurerCash = active.isTreasurer || (active.isChair && members.length <= 1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // Step 1: Choose contribution pot (Exact Stitch SelfPromptContribute.html)
        HazinaFadeSlide(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Choose contribution pot',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Gap(12),
              for (final r in participatingRules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _StitchPotRadioCard(
                    title: '${r.name} · ${formatKes(r.amount, currency: active.currency)}',
                    subtitle: '${r.isMandatory ? 'Mandatory' : 'Optional'} · ${r.displayFrequency}',
                    selected: !isCustomSelected && effectiveSelfRule?.id == r.id,
                    onTap: () => _selectPotOption(r),
                  ),
                ),
              _StitchPotRadioCard(
                title: 'Custom',
                subtitle: 'Enter any KES amount',
                selected: isCustomSelected,
                onTap: () => _selectPotOption(null, isCustom: true),
              ),
            ],
          ),
        ),
        const Gap(22),

        // Step 2: Confirm KES amount (Exact Stitch SelfPromptContribute.html)
        HazinaFadeSlide(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '2. Confirm KES amount',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Gap(12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount to contribute',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Text(
                              active.currency,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: TextField(
                                controller: _mpesaAmtCtrl,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                                decoration: const InputDecoration(
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 4),
                                  hintText: '0',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(14),
                      Divider(height: 1, color: colorScheme.outlineVariant),
                      const Gap(12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'M-Pesa STK Push to',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            auth.user?.phone ?? '+254 7XX XXX XXX',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _payViaMpesa(
                            groupId: active.groupId,
                            membershipId: active.membershipId,
                            memberName: auth.user?.fullName ?? 'You',
                            activeRule: effectiveSelfRule,
                          ),
                        ),
                  icon: const Icon(Icons.send_to_mobile_rounded, size: 19),
                  label: Text(_busy ? 'Sending Prompt...' : 'Prompt M-Pesa Payment'),
                ),
              ),
              const Gap(8),
              Center(
                child: Text(
                  'Works offline-first: queues if signal is low and syncs automatically.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),

        // Progressive Extras (Loan Request when enabled, Chair Setup, Treasurer Cash Desk)
        if (active.enableLoans || active.isChair || canRecordTreasurerCash) ...[
          const Gap(26),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const Gap(18),
        ],

        if (active.enableLoans)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _showLoanForm = !_showLoanForm),
                        child: Row(
                          children: [
                            Icon(Icons.request_quote_outlined, color: colorScheme.primary),
                            const Gap(10),
                            const Expanded(
                              child: Text(
                                'Request a Chama Loan',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Icon(
                              _showLoanForm ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (_showLoanForm) ...[
                        const Gap(14),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _loanAmtCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Principal (KES)'),
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: TextField(
                                controller: _loanTermCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Months'),
                              ),
                            ),
                          ],
                        ),
                        const Gap(10),
                        TextField(
                          controller: _loanPurposeCtrl,
                          decoration: const InputDecoration(labelText: 'Purpose'),
                        ),
                        const Gap(12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _busy ? null : () => unawaited(_requestLoan(active.groupId)),
                            child: const Text('Submit Loan Application'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

        if (canRecordTreasurerCash)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _showTreasurerForm = !_showTreasurerForm),
                        child: Row(
                          children: [
                            Icon(Icons.offline_pin_outlined, color: colorScheme.primary),
                            const Gap(10),
                            const Expanded(
                              child: Text(
                                'Treasurer: Log Cash / Manual Collection',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Icon(
                              _showTreasurerForm
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                            ),
                          ],
                        ),
                      ),
                      if (_showTreasurerForm) ...[
                        const Gap(14),
                        if (members.isNotEmpty)
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: effectiveMemberId,
                            decoration: const InputDecoration(labelText: 'Member'),
                            items: [
                              for (final m in members)
                                DropdownMenuItem(
                                  value: m.id,
                                  child: Text('${m.fullName} (${m.role})'),
                                ),
                            ],
                            onChanged: (val) => setState(() => _selectedMemberId = val),
                          ),
                        if (rules.isNotEmpty) ...[
                          const Gap(10),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: effectiveCashRule?.id,
                            decoration: const InputDecoration(labelText: 'Contribution Pot'),
                            items: [
                              for (final r in rules)
                                DropdownMenuItem(
                                  value: r.id,
                                  child: Text('${r.name} (${formatKes(r.amount)})'),
                                ),
                            ],
                            onChanged: (val) {
                              final chosen = rules.where((r) => r.id == val).firstOrNull;
                              setState(() {
                                _selectedCashRuleId = val;
                                if (chosen != null) {
                                  _cashAmtCtrl.text = (double.tryParse(chosen.amount) ?? 1000)
                                      .toStringAsFixed(0);
                                }
                              });
                            },
                          ),
                        ],
                        const Gap(10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _cashAmtCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Amount (KES)'),
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _selectedMethod,
                                decoration: const InputDecoration(labelText: 'Method'),
                                items: const [
                                  DropdownMenuItem(value: 'CASH', child: Text('CASH')),
                                  DropdownMenuItem(value: 'MPESA', child: Text('MPESA')),
                                  DropdownMenuItem(value: 'BANK_TRANSFER', child: Text('BANK')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedMethod = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const Gap(10),
                        TextField(
                          controller: _cashRefCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Receipt / Reference (optional)',
                          ),
                        ),
                        const Gap(12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => unawaited(
                                    _logOfflineContribution(
                                      groupId: active.groupId,
                                      memberId: effectiveMemberId,
                                      memberName: effectiveMemberName,
                                      cashRule: effectiveCashRule,
                                    ),
                                  ),
                            icon: const Icon(Icons.save_alt_rounded, size: 18),
                            label: const Text('Record & Queue Contribution'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

        if (active.isChair)
          Card(
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              leading: Icon(Icons.tune_rounded, color: colorScheme.primary),
              title: const Text(
                'Chama Setup & Rules',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Adjust contributions, schedules, loans & roles anytime'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ChamaOnboardingSettingsScreen(groupId: active.groupId),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StitchPotRadioCard extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? colorScheme.surfaceContainerLow : colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? colorScheme.primary : colorScheme.outline,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
