import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:flutter_starter/features/setup/data/chama_setup_repository.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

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

  void _selectSelfPot(RulePotItem? rule) {
    setState(() {
      _selectedRuleId = rule?.id;
      if (rule != null) {
        final parsed = double.tryParse(rule.amount) ?? 1000;
        _mpesaAmtCtrl.text = parsed.toStringAsFixed(0);
      }
    });
  }

  Future<void> _payViaMpesa(String groupId, RulePotItem? activeRule) async {
    final amountText = _mpesaAmtCtrl.text.trim();
    if ((double.tryParse(amountText) ?? 0) <= 0) {
      _notify('Enter a valid KES amount');
      return;
    }

    setState(() => _busy = true);
    try {
      final category = activeRule == null
          ? 'MONTHLY_DUES'
          : (activeRule.isMerryGoRound ? 'MERRY_GO_ROUND' : 'MONTHLY_DUES');
      await ref
          .read(chamaSetupRepositoryProvider)
          .promptSelfContribution(
            groupId: groupId,
            amount: amountText,
            ruleId: activeRule?.id,
            category: category,
          );
      _notify(
        activeRule != null
            ? 'M-Pesa prompt reconciled into "${activeRule.name}"!'
            : 'M-Pesa STK prompt reconciled & posted to Chama ledger!',
      );
    } on Object catch (e) {
      _notify(
        ChamaSetupRepository.extractError(
          e,
          'M-Pesa STK Push requires active network connectivity',
        ),
      );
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
            amount: _cashAmtCtrl.text.trim(),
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
    final effectiveSelfRule = _selectedRuleId == 'CUSTOM'
        ? null
        : (participatingRules.where((r) => r.id == _selectedRuleId).firstOrNull ??
              participatingRules.firstOrNull);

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

    final principalPreview = double.tryParse(_loanAmtCtrl.text) ?? 0;
    final termPreview = (int.tryParse(_loanTermCtrl.text) ?? 3).clamp(1, 36);
    final estMonthly = principalPreview > 0 ? ((principalPreview * 1.10) / termPreview) : 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Self-Prompt Contribution Card (for every user)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.send_to_mobile_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Prompt Yourself & Contribute',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Choose what you are giving towards and trigger M-Pesa STK',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (participatingRules.isNotEmpty) ...[
                  const Gap(14),
                  Text(
                    'Select Contribution Pot',
                    style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Gap(8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in participatingRules)
                        ChoiceChip(
                          label: Text('${r.name} (${formatKes(r.amount)})'),
                          selected: effectiveSelfRule?.id == r.id,
                          onSelected: (_) => _selectSelfPot(r),
                        ),
                      ChoiceChip(
                        label: const Text('Custom Savings'),
                        selected: _selectedRuleId == 'CUSTOM',
                        onSelected: (_) => setState(() => _selectedRuleId = 'CUSTOM'),
                      ),
                    ],
                  ),
                ],
                const Gap(14),
                TextField(
                  controller: _mpesaAmtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount You Are Giving (KES)',
                    helperText: effectiveSelfRule != null
                        ? 'Target: ${formatKes(effectiveSelfRule.amount)} (${effectiveSelfRule.frequency}) — you can pay full or partial'
                        : 'Posted directly to your personal Chama savings ledger',
                  ),
                ),
                const Gap(14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_payViaMpesa(active.groupId, effectiveSelfRule)),
                    icon: const Icon(Icons.phone_android_rounded),
                    label: Text(
                      effectiveSelfRule != null
                          ? 'Prompt M-Pesa for ${effectiveSelfRule.name}'
                          : 'Send M-Pesa STK Prompt',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Request Chama Loan (ONLY shown when Chama offers loans!)
        if (active.enableLoans) ...[
          const Gap(16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.request_quote_rounded,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                      const Gap(10),
                      Text(
                        'Request Chama Loan',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const Gap(14),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _loanAmtCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Principal (KES)'),
                        ),
                      ),
                      const Gap(10),
                      Expanded(
                        child: TextField(
                          controller: _loanTermCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Months'),
                        ),
                      ),
                    ],
                  ),
                  const Gap(10),
                  TextField(
                    controller: _loanPurposeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Purpose (e.g. Retail Stock / School Fees)',
                    ),
                  ),
                  const Gap(8),
                  Text(
                    'Est. installment: KES ${estMonthly.toStringAsFixed(2)} / month',
                    style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const Gap(12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => unawaited(_requestLoan(active.groupId)),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Submit Loan Application'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],

        // 3. Segregated Chair Desk (Chama Setup & Rules)
        if (active.isChair) ...[
          const Gap(16),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(Icons.tune_rounded, color: colorScheme.onPrimaryContainer),
              ),
              title: const Text(
                'Chairman Setup & Chama Rules',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Edit Chama name, contributions, loans toggle, roles & invite link anytime',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => ChamaOnboardingSettingsScreen(groupId: active.groupId),
                ),
              ),
            ),
          ),
        ],

        // 4. Segregated Treasurer Desk (Offline Cash Collection)
        if (canRecordTreasurerCash) ...[
          const Gap(16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.offline_pin_rounded, color: colorScheme.secondary),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          'Treasurer: Log Cash Collection (Works Offline)',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const Gap(12),
                  if (members.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: effectiveMemberId,
                      decoration: const InputDecoration(labelText: 'Member'),
                      items: [
                        for (final m in members)
                          DropdownMenuItem(value: m.id, child: Text('${m.fullName} (${m.role})')),
                      ],
                      onChanged: (val) => setState(() => _selectedMemberId = val),
                    ),
                  if (rules.isNotEmpty) ...[
                    const Gap(10),
                    DropdownButtonFormField<String>(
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
                    decoration: const InputDecoration(labelText: 'Receipt / Reference (optional)'),
                  ),
                  const Gap(12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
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
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('Queue & Post Contribution'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
