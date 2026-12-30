import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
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
    this.frequencyLabel,
    this.customIntervalCount,
    this.customIntervalUnit,
    this.dueDayOfMonth,
    this.gracePeriodDays = 0,
    this.lateFineAmount = '0.00',
    this.description,
    this.specialOccasions = const [],
  });

  final String name;
  final String? description;
  final String amount;
  final String frequency;
  final String? frequencyLabel;
  final int? customIntervalCount;
  final String? customIntervalUnit;
  final int? dueDayOfMonth;
  final int gracePeriodDays;
  final String lateFineAmount;
  final bool isMandatory;
  final bool isMerryGoRound;
  final List<DraftOccasionItem> specialOccasions;

  String get displayCadence {
    if (frequencyLabel != null && frequencyLabel!.trim().isNotEmpty) {
      return frequencyLabel!.trim();
    }
    if (frequency == 'CUSTOM') {
      final n = customIntervalCount ?? 1;
      return switch (customIntervalUnit) {
        'DAYS' => n == 1 ? 'Daily' : 'Every $n Days',
        'WEEKS' => n == 1 ? 'Weekly' : 'Every $n Weeks',
        'MONTHS' => n == 1 ? 'Monthly' : 'Every $n Months',
        'YEARS' => n == 1 ? 'Yearly' : 'Every $n Years',
        'TIMES_PER_WEEK' => '${n}x per Week',
        'TIMES_PER_MONTH' => '${n}x per Month',
        'TIMES_PER_YEAR' => '${n}x per Year',
        _ => 'Custom Schedule',
      };
    }
    return switch (frequency) {
      'DAILY' => 'Daily',
      'WEEKLY' => 'Weekly',
      'BIWEEKLY' => 'Bi-Weekly',
      'THRICE_MONTHLY' => 'Thrice a Month',
      'MONTHLY' => 'Monthly',
      'QUARTERLY' => 'Quarterly',
      'SEMI_ANNUAL' => 'Half-Yearly',
      'YEARLY' => 'Yearly',
      'AD_HOC' => 'Ad-Hoc (Anytime)',
      'ONE_OFF' => 'One-Off',
      _ => frequency,
    };
  }

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    if (description != null && description!.trim().isNotEmpty) 'description': description!.trim(),
    'amount': sanitizeMoneyInput(amount),
    'frequency': frequency,
    'frequencyLabel': displayCadence,
    'customIntervalCount': ?customIntervalCount,
    'customIntervalUnit': ?customIntervalUnit,
    'isMandatory': isMandatory,
    'isMerryGoRound': isMerryGoRound,
    'dueDayOfMonth': ?dueDayOfMonth,
    'gracePeriodDays': gracePeriodDays,
    'lateFineAmount': sanitizeMoneyInput(lateFineAmount),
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

String sanitizeMoneyInput(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[,\s_]'), '');
  final parsed = double.tryParse(cleaned);
  if (parsed == null || parsed <= 0) return '0.00';
  return parsed.toStringAsFixed(2);
}

@Riverpod(keepAlive: true)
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

  Future<Map<String, dynamic>> previewInvite(String inviteCode) async {
    final res = await _dio.get<Map<String, dynamic>>('/groups/invite-preview/${inviteCode.trim()}');
    return res.data ?? const <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> listCustomRoles(String groupId) async {
    final res = await _dio.get<List<dynamic>>('/groups/$groupId/custom-roles');
    return (res.data ?? const <dynamic>[]).whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createCustomRole({
    required String groupId,
    required String name,
    required List<String> permissions,
    String? description,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/custom-roles',
      data: {
        'name': name.trim(),
        if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
        'permissions': permissions,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
    return res.data ?? const <String, dynamic>{};
  }

  Future<void> deleteCustomRole({required String groupId, required String customRoleId}) async {
    await _dio.delete<Map<String, dynamic>>('/groups/$groupId/custom-roles/$customRoleId');
    await _ref.read(syncControllerProvider.notifier).syncNow();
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
    String collectionChannelType = 'SEND_MONEY',
    String? collectionChannelNumber,
    String? collectionAccountRef,
  }) async {
    final primaryAmount = rules.isNotEmpty ? sanitizeMoneyInput(rules.first.amount) : '1000.00';
    final cleanCap = (maxLoanAmount == null || maxLoanAmount.trim().isEmpty)
        ? null
        : sanitizeMoneyInput(maxLoanAmount);
    final payload = <String, dynamic>{
      'name': name.trim(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'enableLoans': enableLoans,
      'contributionAmount': primaryAmount,
      'loanInterestRatePercent': loanInterestRatePercent,
      'loanInterestType': loanInterestType,
      'maxLoanMultiplier': maxLoanMultiplier,
      'collectionChannelType': collectionChannelType,
      if (collectionChannelNumber != null && collectionChannelNumber.trim().isNotEmpty)
        'collectionChannelNumber': collectionChannelNumber.trim(),
      if (collectionAccountRef != null && collectionAccountRef.trim().isNotEmpty)
        'collectionAccountRef': collectionAccountRef.trim(),
      if (enableLoans && cleanCap != null && cleanCap != '0.00') 'maxLoanAmount': cleanCap,
      if (rules.isNotEmpty) 'rules': rules.map((r) => r.toJson()).toList(),
      if (initialMembers.isNotEmpty)
        'initialMembers': initialMembers.map((m) => m.toJson()).toList(),
    };

    try {
      final res = await _dio.post<Map<String, dynamic>>('/groups', data: payload);
      final created = res.data ?? const <String, dynamic>{};
      final newId = created['id'] as String?;
      await _ref.read(authControllerProvider.notifier).refreshMemberships();
      if (newId != null && newId.isNotEmpty) {
        await _ref.read(authControllerProvider.notifier).selectGroup(newId);
      }
      await _ref.read(syncControllerProvider.notifier).syncNow();
      return created;
    } on DioException catch (e) {
      // Only fall back to local offline creation when network/server is unreachable
      final isConnectivityFailure =
          e.response == null ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      if (!isConnectivityFailure) {
        rethrow;
      }
      return await _createChamaOffline(
        name: name.trim(),
        enableLoans: enableLoans,
        rules: rules,
        initialMembers: initialMembers,
        payload: payload,
      );
    }
  }

  Future<Map<String, dynamic>> _createChamaOffline({
    required String name,
    required bool enableLoans,
    required List<DraftRuleInput> rules,
    required List<DraftMemberInput> initialMembers,
    required Map<String, dynamic> payload,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final auth = _ref.read(authControllerProvider);
    final localGroupId = generateUuidV4();
    final localMembershipId = generateUuidV4();
    final shortCode = localGroupId.substring(0, 5).toUpperCase();
    final inviteCode = 'HZN-$shortCode';

    await db.upsertGroups([
      CachedGroupsCompanion.insert(
        id: localGroupId,
        name: name,
        enableLoans: Value(enableLoans),
        inviteCode: inviteCode,
        myRole: 'CHAIR',
        myMembershipId: localMembershipId,
        memberCount: Value(1 + initialMembers.length),
      ),
    ]);

    final myName = auth.user?.fullName ?? 'You';
    final myPhone = auth.user?.phone ?? '';
    final memberRows = <CachedMembersCompanion>[
      CachedMembersCompanion.insert(
        id: localMembershipId,
        groupId: localGroupId,
        fullName: myName,
        phone: myPhone,
        role: 'CHAIR',
      ),
      for (final m in initialMembers)
        CachedMembersCompanion.insert(
          id: generateUuidV4(),
          groupId: localGroupId,
          fullName: m.fullName,
          phone: m.phone,
          role: m.displayRole,
        ),
    ];
    await db.replaceMembers(localGroupId, memberRows);

    if (rules.isNotEmpty) {
      final totalMembers = 1 + initialMembers.length;
      await db.replaceRules(
        localGroupId,
        rules.map((r) {
          final amt = double.tryParse(sanitizeMoneyInput(r.amount)) ?? 0;
          final expected = (amt * totalMembers).toStringAsFixed(2);
          final peers = [
            {
              'membershipId': localMembershipId,
              'fullName': myName,
              'role': 'CHAIR',
              'isMe': true,
              'periodPaid': '0.00',
              'totalPaid': '0.00',
              'status': 'PENDING',
            },
            for (final m in initialMembers)
              {
                'membershipId': generateUuidV4(),
                'fullName': m.fullName,
                'role': m.role,
                'isMe': false,
                'periodPaid': '0.00',
                'totalPaid': '0.00',
                'status': r.isMandatory ? 'PENDING' : 'NOT_OPTED_IN',
              },
          ];
          return CachedRulesCompanion.insert(
            id: generateUuidV4(),
            groupId: localGroupId,
            name: r.name,
            description: Value(r.description),
            amount: sanitizeMoneyInput(r.amount),
            frequency: Value(r.displayCadence),
            isMandatory: Value(r.isMandatory),
            isMerryGoRound: Value(r.isMerryGoRound),
            participantCount: Value(totalMembers),
            totalHands: Value(totalMembers),
            dueDayOfMonth: Value(r.dueDayOfMonth),
            gracePeriodDays: Value(r.gracePeriodDays),
            lateFineAmount: Value(sanitizeMoneyInput(r.lateFineAmount)),
            expectedPerRound: Value(expected),
            memberContributionsJson: Value(jsonEncode(peers)),
          );
        }).toList(),
      );
    }

    await db.enqueueSyncOp(
      PendingSyncOpsCompanion.insert(
        idempotencyKey: localGroupId,
        groupId: localGroupId,
        entityType: 'GROUP_CREATE',
        localEntityId: localGroupId,
        endpoint: '/groups',
        httpMethod: 'POST',
        payloadJson: jsonEncode(payload),
      ),
    );

    await _ref
        .read(authControllerProvider.notifier)
        .addLocalCreatedMembership(
          MobileMembership(
            membershipId: localMembershipId,
            groupId: localGroupId,
            groupName: name,
            currency: 'KES',
            role: 'CHAIR',
            inviteCode: inviteCode,
            enableLoans: enableLoans,
          ),
        );

    return {'id': localGroupId, 'name': name, 'inviteCode': inviteCode, 'offlineQueued': true};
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
    String? collectionChannelType,
    String? collectionChannelNumber,
    String? collectionAccountRef,
  }) async {
    final cleanCap = (maxLoanAmount == null || maxLoanAmount.trim().isEmpty)
        ? null
        : sanitizeMoneyInput(maxLoanAmount);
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
        'maxLoanAmount': (!enableLoans || cleanCap == null || cleanCap == '0.00') ? null : cleanCap,
        'collectionChannelType': ?collectionChannelType,
        'collectionChannelNumber':
            (collectionChannelNumber == null || collectionChannelNumber.trim().isEmpty)
            ? null
            : collectionChannelNumber.trim(),
        'collectionAccountRef':
            (collectionAccountRef == null || collectionAccountRef.trim().isEmpty)
            ? null
            : collectionAccountRef.trim(),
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
        if (amount != null) 'amount': sanitizeMoneyInput(amount),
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
    int handsCount = 1,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/opt-in',
      data: {'optIn': optIn, 'handsCount': handsCount},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> setMemberHands({
    required String groupId,
    required String ruleId,
    required String membershipId,
    required int handsCount,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/hands',
      data: {'membershipId': membershipId, 'handsCount': handsCount},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<void> midCycleJoin({
    required String groupId,
    required String ruleId,
    required String membershipId,
    int handsCount = 1,
    String? catchUpAmount,
  }) async {
    final cleanCatchUp = (catchUpAmount == null || catchUpAmount.trim().isEmpty)
        ? null
        : sanitizeMoneyInput(catchUpAmount);
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/mid-cycle-join',
      data: {
        'membershipId': membershipId,
        'handsCount': handsCount,
        'catchUpAmount': ?cleanCatchUp,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<Map<String, dynamic>> applyLateFines({
    required String groupId,
    required String ruleId,
    bool forceBeforeGrace = true,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/apply-late-fines',
      data: {'forceBeforeGrace': forceBeforeGrace},
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
    return res.data ?? const <String, dynamic>{};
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
    String? transactionFee,
  }) async {
    final cleanFee = (transactionFee == null || transactionFee.trim().isEmpty)
        ? null
        : sanitizeMoneyInput(transactionFee);
    await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/rules/$ruleId/slots/$slotId/payout',
      data: {
        'idempotencyKey': generateUuidV4(),
        if (amount != null && amount.isNotEmpty) 'amount': sanitizeMoneyInput(amount),
        if (cleanFee != null && cleanFee != '0.00') 'transactionFee': cleanFee,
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
    List<String>? extraRoles,
    String? customRoleId,
    bool updateCustomRole = false,
  }) async {
    await _dio.patch<Map<String, dynamic>>(
      '/groups/$groupId/members/$membershipId/role',
      data: {
        'role': role,
        'isAssistant': isAssistant,
        'extraRoles': ?extraRoles,
        if (updateCustomRole) 'customRoleId': customRoleId,
      },
    );
    await _ref.read(authControllerProvider.notifier).refreshMemberships();
    await _ref.read(syncControllerProvider.notifier).syncNow();
  }

  Future<Map<String, dynamic>> submitSplitContribution({
    required String groupId,
    required List<Map<String, String>> allocations,
    String? ruleId,
    String category = 'MONTHLY_DUES',
    String paymentMethod = 'MPESA',
    String? externalRef,
    String? notes,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/groups/$groupId/contributions/split',
      data: {
        'idempotencyKey': generateUuidV4(),
        if (ruleId != null && ruleId.isNotEmpty) 'ruleId': ruleId,
        'category': category,
        'periodMonth': currentPeriodMonth(),
        'paymentMethod': paymentMethod,
        if (externalRef != null && externalRef.trim().isNotEmpty) 'externalRef': externalRef.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'allocations': allocations,
      },
    );
    await _ref.read(syncControllerProvider.notifier).syncNow();
    return res.data ?? const <String, dynamic>{};
  }

  Future<void> removeMember({required String groupId, required String membershipId}) async {
    await _dio.delete<Map<String, dynamic>>('/groups/$groupId/members/$membershipId');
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
        'amount': sanitizeMoneyInput(amount),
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
        'principalAmount': sanitizeMoneyInput(principalAmount),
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
        final issues = data['issues'];
        if (issues is List<dynamic> && issues.isNotEmpty) {
          final first = issues.first;
          if (first is Map<String, dynamic>) {
            final path = first['path']?.toString() ?? '';
            final message = first['message']?.toString() ?? '';
            if (message.isNotEmpty) {
              return path.isNotEmpty ? '$path: $message' : message;
            }
          }
        }
        final msg = data['message'];
        if (msg is String && msg.isNotEmpty) return msg;
      }
    }
    return fallback;
  }
}
