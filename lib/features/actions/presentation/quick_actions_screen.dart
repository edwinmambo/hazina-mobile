import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class QuickActionsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends ConsumerState<QuickActionsScreen> {
  final _mpesaAmtCtrl = TextEditingController(text: '5000');
  final _loanAmtCtrl = TextEditingController(text: '15000');
  final _loanTermCtrl = TextEditingController(text: '3');
  final _loanPurposeCtrl = TextEditingController();

  final _cashAmtCtrl = TextEditingController(text: '5000');
  final _cashRefCtrl = TextEditingController();
  String? _selectedMemberId;
  String _selectedMethod = 'CASH';
  String _selectedCategory = 'MONTHLY_DUES';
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

  Future<void> _payViaMpesa(String groupId) async {
    setState(() => _busy = true);
    try {
      final dio = ref.read(dioClientProvider);
      await dio.post<Map<String, dynamic>>(
        '/groups/$groupId/payments/stk-push',
        data: {
          'idempotencyKey': generateUuidV4(),
          'amount': _mpesaAmtCtrl.text.trim(),
          'purpose': 'CONTRIBUTION',
          'contributionCategory': 'MONTHLY_DUES',
          'periodMonth': currentPeriodMonth(),
          'autoCompleteMock': true,
        },
      );
      await ref.read(syncControllerProvider.notifier).syncNow();
      _notify('M-Pesa STK Push reconciled & posted to Chama ledger!');
    } on DioException {
      _notify('M-Pesa STK Push requires active network connectivity');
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
      final dio = ref.read(dioClientProvider);
      await dio.post<Map<String, dynamic>>(
        '/groups/$groupId/loans',
        data: {
          'idempotencyKey': generateUuidV4(),
          'principalAmount': _loanAmtCtrl.text.trim(),
          'termMonths': int.tryParse(_loanTermCtrl.text.trim()) ?? 3,
          'purpose': _loanPurposeCtrl.text.trim(),
        },
      );
      _loanPurposeCtrl.clear();
      await ref.read(syncControllerProvider.notifier).syncNow();
      _notify('Loan request submitted for Chair/Treasurer approval');
    } on DioException catch (e) {
      final msg = e.response?.data is Map<String, dynamic>
          ? ((e.response!.data as Map<String, dynamic>)['message']?.toString() ??
                'Loan request declined')
          : 'Loan request failed';
      _notify(msg);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logOfflineContribution(String groupId, String memberId, String memberName) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(syncControllerProvider.notifier)
          .queueManualContribution(
            groupId: groupId,
            membershipId: memberId,
            memberName: memberName,
            amount: _cashAmtCtrl.text.trim(),
            category: _selectedCategory,
            paymentMethod: _selectedMethod,
            externalRef: _cashRefCtrl.text.trim().isEmpty ? null : _cashRefCtrl.text.trim(),
          );
      _cashRefCtrl.clear();
      _notify('Contribution saved to offline outbox & synced when online!');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final active = auth.activeMembership;
    if (active == null) {
      return const Center(child: Text('Select a Chama first.'));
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

    final principalPreview = double.tryParse(_loanAmtCtrl.text) ?? 0;
    final termPreview = (int.tryParse(_loanTermCtrl.text) ?? 3).clamp(1, 36);
    final estMonthly = principalPreview > 0 ? ((principalPreview * 1.10) / termPreview) : 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.phone_android_rounded, color: Color(0xFF059669)),
                    const Gap(8),
                    Text(
                      'Pay via M-Pesa (Daraja STK Push)',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const Gap(12),
                TextField(
                  controller: _mpesaAmtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Contribution Amount (KES)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const Gap(12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => unawaited(_payViaMpesa(active.groupId)),
                    icon: const Icon(Icons.send_to_mobile_rounded),
                    label: const Text('Send M-Pesa STK Prompt'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.request_quote_rounded, color: Color(0xFF0284C7)),
                    const Gap(8),
                    Text(
                      'Request Chama Loan',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const Gap(12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _loanAmtCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Principal (KES)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      child: TextField(
                        controller: _loanTermCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Months',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(10),
                TextField(
                  controller: _loanPurposeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Purpose (e.g. Retail Stock / School Fees)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const Gap(8),
                Text(
                  'Est. installment (10% flat): KES ${estMonthly.toStringAsFixed(2)} / month',
                  style: Theme.of(context).textTheme.bodySmall,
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
        const Gap(16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.offline_pin_rounded, color: Color(0xFFD97706)),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        'Log Cash / Manual Contribution (Works Offline)',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const Gap(6),
                if (!active.canManageFinances)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Restricted to CHAIR and TREASURER roles. Switch to Wanjiku or Otieno to record cash collections offline.',
                      style: TextStyle(fontSize: 13),
                    ),
                  )
                else ...[
                  const Gap(8),
                  if (members.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: effectiveMemberId,
                      decoration: const InputDecoration(
                        labelText: 'Member',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (final m in members)
                          DropdownMenuItem(value: m.id, child: Text('${m.fullName} (${m.role})')),
                      ],
                      onChanged: (val) => setState(() => _selectedMemberId = val),
                    ),
                  const Gap(10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cashAmtCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Amount (KES)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const Gap(10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedMethod,
                          decoration: const InputDecoration(
                            labelText: 'Method',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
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
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Fund Category',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'MONTHLY_DUES', child: Text('MONTHLY_DUES')),
                      DropdownMenuItem(value: 'MERRY_GO_ROUND', child: Text('MERRY_GO_ROUND')),
                      DropdownMenuItem(value: 'SPECIAL_FUND', child: Text('SPECIAL_FUND')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const Gap(10),
                  TextField(
                    controller: _cashRefCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Receipt / Reference (optional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const Gap(12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _busy
                          ? null
                          : () => unawaited(
                              _logOfflineContribution(
                                active.groupId,
                                effectiveMemberId,
                                effectiveMemberName,
                              ),
                            ),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('Queue & Post Contribution'),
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
}
