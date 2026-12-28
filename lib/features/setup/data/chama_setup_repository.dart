import 'package:dio/dio.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chama_setup_repository.g.dart';

class DraftOccasionItem {
  const new({required this.occasionTitle, this.periodLabel});

  final String occasionTitle;
  final String? periodLabel;

  Map<String, dynamic> toJson() => {
    'occasionTitle': occasionTitle,
    if (periodLabel != null && periodLabel!.trim().isNotEmpty) 'periodLabel': periodLabel!.trim(),
  };
}

class DraftRuleInput {
  const new({
    required this.name,
    required this.amount,
    required this.frequency,
    required this.isMandatory,
    required this.isMerryGoRound,
    this.description,
    this.specialOccasions = const [],
  });

  final String name;
  final String? description;
  final String amount;
  final String frequency;
  final bool isMandatory;
  final bool isMerryGoRound;
  final List<DraftOccasionItem> specialOccasions;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    if (description != null && description!.trim().isNotEmpty) 'description': description!.trim(),
    'amount': amount.trim(),
    'frequency': frequency,
    'isMandatory': isMandatory,
    'isMerryGoRound': isMerryGoRound,
    if (isMerryGoRound && specialOccasions.isNotEmpty)
      'specialOccasions': specialOccasions.map((o) => o.toJson()).toList(),
  };
}

class DraftMemberInput {
  const new({
    required this.fullName,
    required this.phone,
    required this.role,
    this.isAssistant = false,
  });

  final String fullName;
  final String phone;
  final String role;
  final bool isAssistant;

  String get displayRole => isAssistant ? 'Assistant $role' : role;

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'role': role,
    'isAssistant': isAssistant,
  };
}

@riverpod
ChamaSetupRepository chamaSetupRepository(Ref ref) {
  return ChamaSetupRepository(ref);
}

class ChamaSetupRepository {
  const new(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioClientProvider);

  Future<Map<String, dynamic>> fetchGroupDetails(String groupId) async {
    final res = await _dio.get<Map<String, dynamic>>('/groups/$groupId');
    return res.data ?? const <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> fetchGroupLoans(String groupId) async {
    final res = await _dio.get<List<dynamic>>('/groups/$groupId/loans');
    final items = res.data ?? const <dynamic>[];
    return items.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createChama({
    required String name,
    required bool enableLoans,
    required double loanInterestRatePercent,
    required String loanInterestType,
    required double maxLoanMultiplier,
    required List<DraftRuleInput> rules,
    required List<DraftMemberInput> initialMembers,
    String? description,
    String? maxLoanAmount,
  }) async {
    final primaryAmount = rules.isNotEmpty ? rules.first.amount : '1000.00';
    final res = await _dio.post<Map<String, dynamic>>(
      '/groups',
      data: {
        'name': name.trim(),
        if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
        'enableLoans': enableLoans,
        'contributionAmount': primaryAmount,
        'loanInterestRatePercent': loanInterestRatePercent,
        'loanInterestType': loanInterestType,
        'maxLoanMultiplier': maxLoanMultiplier,
        if (enableLoans && maxLoanAmount != null && maxLoanAmount.trim().isNotEmpty)
          'maxLoanAmount': maxLoanAmount.trim(),
        if (rules.isNotEmpty) 'rules': rules.map((r) => r.toJson()).toList(),
        if (initialMembers.isNotEmpty)
          'initialMembers': initialMembers.map((m) => m.toJson()).toList(),
      },
    );

    final created = res.data ?? const <String, dynamic>{};
    final newId = created['id'] as String?;
    await _ref.read(authControllerProvider.notifier).refreshMemberships();
    if (newId != null && newId.isNotEmpty) {
      await _ref.read(authControllerProvider.notifier).selectGroup(newId);
    }
    await _ref.read(syncControllerProvider.notifier).syncNow();
    return created;
  }

  Future<void> updateChamaSettings({
    required String groupId,
    required String name,
    required bool enableLoans,
    required double loanInterestRatePercent,
    required String loanInterestType,
    required double maxLoanMultiplier,
    String? description,
    String? maxLoanAmount,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/groups/$groupId/settings',
      data: {
        'name': name.trim(),
        'description': (description == null || description.trim().isEmpty)
            ? null
            : description.trim(),
        'enableLoans': enableLoans,
        'loanInterestRatePercent': loanInterestRatePercent,
        'loanInterestType': loanInterestType,
        'maxLoanMultiplier': maxLoanMultiplier,
        'maxLoanAmount': (!enableLoans || maxLoanAmount == null || maxLoanAmount.trim().isEmpty)
            ? null
            : maxLoanAmount.trim(),
      },
    );
    await _ref.read(authControllerProvider.notifier).refreshMemberships();
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> addContributionRule({required String groupId, required DraftRuleInput rule}) async {
    await _dio.post<Map<String, dynamic>>('/groups/$groupId/rules', data: rule.toJson());
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> updateRule({
    required String groupId,
    required String ruleId,
    String? name,
    String? amount,
    String? frequency,
    bool? isMandatory,
    bool? isOptInLocked,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId',
      data: {
        'name': ?name,
        'amount': ?amount,
        'frequency': ?frequency,
        'isMandatory': ?isMandatory,
        'isOptInLocked': ?isOptInLocked,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> toggleRuleOptIn({
    required String groupId,
    required String ruleId,
    required bool optIn,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/opt-in',
      data: {'optIn': optIn},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> ballotShuffle({required String groupId, required String ruleId}) async {
    await _dio.post<Map<String, dynamic>>('/groups/$groupId/rules/$ruleId/ballot-shuffle');
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> swapSlots({
    required String groupId,
    required String ruleId,
    required String slotAId,
    required String slotBId,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/swap-slots',
      data: {'slotAId': slotAId, 'slotBId': slotBId},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> disburseSlotPayout({
    required String groupId,
    required String ruleId,
    required String slotId,
    String? amount,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/slots/$slotId/payout',
      data: {
        'idempotencyKey': generateUuidV4(),
        if (amount != null && amount.isNotEmpty) 'amount': amount,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> manualAddMember({required String groupId, required DraftMemberInput member}) async {
    await _dio.post<Map<String, dynamic>>('/groups/$groupId/members/manual', data: member.toJson());
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> updateMemberRole({
    required String groupId,
    required String membershipId,
    required String role,
    required bool isAssistant,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/groups/$groupId/members/$membershipId/role',
      data: {'role': role, 'isAssistant': isAssistant},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> promptSelfContribution({
    required String groupId,
    required String amount,
    String? ruleId,
    String category = 'MONTHLY_DUES',
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/payments/stk-push',
      data: {
        'idempotencyKey': generateUuidV4(),
        'amount': amount.trim(),
        'purpose': 'CONTRIBUTION',
        if (ruleId != null && ruleId.isNotEmpty) 'ruleId': ruleId,
        'contributionCategory': category,
        'periodMonth': currentPeriodMonth(),
        'autoCompleteMock': true,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> requestLoan({
    required String groupId,
    required String principalAmount,
    required int termMonths,
    required String purpose,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/loans',
      data: {
        'idempotencyKey': generateUuidV4(),
        'principalAmount': principalAmount.trim(),
        'termMonths': termMonths,
        'purpose': purpose.trim(),
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> reviewLoan({
    required String groupId,
    required String loanId,
    required String action,
    String? rejectionReason,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/groups/$groupId/loans/$loanId/review',
      data: {'action': action, 'rejectionReason': ?rejectionReason},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> disburseLoan({required String groupId, required String loanId}) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/loans/$loanId/disburse',
      data: {'idempotencyKey': generateUuidV4()},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  static String extractError(Object err, String fallback) {
    if (err is DioException) {
      final data = err.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    }
    return fallback;
  }
}
