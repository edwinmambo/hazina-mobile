import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/sync/sync_models.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_controller.g.dart';

class SyncState {
  const new({this.isSyncing = false, this.lastSyncedAt, this.lastMessage});

  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final String? lastMessage;

  SyncState copyWith({bool? isSyncing, DateTime? lastSyncedAt, String? lastMessage}) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

@Riverpod(keepAlive: true)
Stream<List<SyncOpItem>> pendingSyncOpsStream(Ref ref) {
  return ref
      .watch(appDatabaseProvider)
      .watchPendingSyncOps()
      .map(
        (rows) => rows
            .map(
              (r) => SyncOpItem(
                id: r.id,
                idempotencyKey: r.idempotencyKey,
                groupId: r.groupId,
                entityType: r.entityType,
                httpMethod: r.httpMethod,
                status: r.status,
                lastError: r.lastError,
              ),
            )
            .toList(),
      );
}

@riverpod
Stream<List<RulePotItem>> groupRulesStream(Ref ref, String groupId) {
  return ref
      .watch(appDatabaseProvider)
      .watchRules(groupId)
      .map(
        (rows) => rows
            .map(
              (r) => RulePotItem(
                id: r.id,
                groupId: r.groupId,
                name: r.name,
                description: r.description,
                amount: r.amount,
                frequency: r.frequency,
                isMandatory: r.isMandatory,
                isMerryGoRound: r.isMerryGoRound,
                isOptInLocked: r.isOptInLocked,
                isParticipating: r.isParticipating,
                myPeriodContributed: r.myPeriodContributed,
                myTotalContributed: r.myTotalContributed,
                myStatus: r.myStatus,
                participantCount: r.participantCount,
                expectedPerRound: r.expectedPerRound,
                currentPeriodCollected: r.currentPeriodCollected,
                totalHands: r.totalHands,
                dueDayOfMonth: r.dueDayOfMonth,
                gracePeriodDays: r.gracePeriodDays,
                lateFineAmount: r.lateFineAmount,
                whatsappSummary: r.whatsappSummary,
                memberContributionsJson: r.memberContributionsJson,
                slotsJson: r.slotsJson,
              ),
            )
            .toList(),
      );
}

@riverpod
Stream<GroupOverviewItem?> activeGroupOverview(Ref ref, String groupId) {
  return ref.watch(appDatabaseProvider).watchGroupById(groupId).map((row) {
    if (row == null) return null;
    return GroupOverviewItem(
      id: row.id,
      name: row.name,
      currency: row.currency,
      poolBalance: row.poolBalance,
      totalSavings: row.totalSavings,
      activeLoansPrincipal: row.activeLoansPrincipal,
      operatingExpenses: row.operatingExpenses,
      memberCount: row.memberCount,
    );
  });
}

@riverpod
Stream<MemberSummaryItem?> activeMemberSummary(Ref ref, String groupId) {
  return ref.watch(appDatabaseProvider).watchMemberSummary(groupId).map((row) {
    if (row == null) return null;
    return MemberSummaryItem(
      groupId: row.groupId,
      membershipId: row.membershipId,
      currency: row.currency,
      savingsBalance: row.savingsBalance,
      welfareBalance: row.welfareBalance,
      totalEquity: row.totalEquity,
      activeLoanPrincipal: row.activeLoanPrincipal,
      unpaidFines: row.unpaidFines,
      monthlyContributionTarget: row.monthlyContributionTarget,
      currentMonthPaid: row.currentMonthPaid,
      contributionStreakMonths: row.contributionStreakMonths,
      nextDueDate: row.nextDueDate,
      sparklineJson: row.sparklineJson,
    );
  });
}

@riverpod
Stream<List<MemberItem>> groupMembersStream(Ref ref, String groupId) {
  return ref
      .watch(appDatabaseProvider)
      .watchMembers(groupId)
      .map(
        (rows) => rows
            .map(
              (r) => MemberItem(
                id: r.id,
                groupId: r.groupId,
                fullName: r.fullName,
                phone: r.phone,
                role: r.role,
                savings: r.savings,
                loanPrincipal: r.loanPrincipal,
              ),
            )
            .toList(),
      );
}

@riverpod
Stream<List<ContributionItem>> groupContributionsStream(Ref ref, String groupId) {
  return ref
      .watch(appDatabaseProvider)
      .watchContributions(groupId)
      .map(
        (rows) => rows
            .map(
              (r) => ContributionItem(
                id: r.id,
                groupId: r.groupId,
                memberName: r.memberName,
                category: r.category,
                amount: r.amount,
                periodMonth: r.periodMonth,
                paymentMethod: r.paymentMethod,
                externalRef: r.externalRef,
                paidAt: r.paidAt,
                syncStatus: r.syncStatus,
                idempotencyKey: r.idempotencyKey,
              ),
            )
            .toList(),
      );
}

@riverpod
Stream<List<MeetingItem>> groupMeetingsStream(Ref ref, String groupId) {
  return ref
      .watch(appDatabaseProvider)
      .watchMeetings(groupId)
      .map(
        (rows) => rows
            .map(
              (r) => MeetingItem(
                id: r.id,
                groupId: r.groupId,
                title: r.title,
                scheduledAt: r.scheduledAt,
                location: r.location,
                minutes: r.minutes,
                attendancesJson: r.attendancesJson,
                syncStatus: r.syncStatus,
                idempotencyKey: r.idempotencyKey,
              ),
            )
            .toList(),
      );
}

@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  @override
  SyncState build() {
    ref
      ..listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
        final wasOffline = previous?.value == false;
        final nowOnline = next.value == true;
        if (wasOffline && nowOnline) {
          unawaited(syncNow());
        }
      })
      ..listen(authControllerProvider, (prev, next) {
        final groupId = next.activeMembership?.groupId;
        if (groupId != null && groupId != prev?.activeMembership?.groupId) {
          unawaited(syncNow());
        }
      });

    return const SyncState();
  }

  Future<void> syncNow() async {
    if (state.isSyncing) return;
    final auth = ref.read(authControllerProvider);
    final activeGroup = auth.activeMembership?.groupId;
    if (!auth.isAuthenticated || activeGroup == null) return;

    final simulatedOffline = ref.read(simulatedOfflineProvider);
    final online = !simulatedOffline && (ref.read(isOnlineProvider).value ?? false);
    if (!online) {
      state = state.copyWith(lastMessage: 'Offline — changes queued in local Drift SQLite');
      return;
    }

    state = state.copyWith(isSyncing: true);
    try {
      await _flushPendingOutbox();
      if (!ref.mounted) return;
      final effectiveGroup =
          ref.read(authControllerProvider).activeMembership?.groupId ?? activeGroup;
      await refreshGroupCaches(effectiveGroup);
      if (!ref.mounted) return;
      state = SyncState(
        lastSyncedAt: DateTime.now(),
        lastMessage: 'All records synced with Hazina Ledger',
      );
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSyncing: false,
        lastMessage: 'Using offline SQLite cache — sync will retry on reconnect',
      );
    }
  }

  Future<void> _flushPendingOutbox() async {
    final db = ref.read(appDatabaseProvider);
    final dio = ref.read(dioClientProvider);
    final queue = await db.getOutboxQueue();

    for (final op in queue) {
      final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;
      try {
        if (op.httpMethod == 'PUT') {
          await dio.put<dynamic>(op.endpoint, data: payload);
        } else {
          final res = await dio.post<dynamic>(op.endpoint, data: payload);
          if (op.entityType == 'GROUP_CREATE' && res.data is Map<String, dynamic>) {
            final created = res.data as Map<String, dynamic>;
            final serverId = created['id'] as String?;
            await db.deleteLocalGroup(op.localEntityId);
            await ref.read(authControllerProvider.notifier).refreshMemberships();
            if (serverId != null && serverId.isNotEmpty) {
              await ref.read(authControllerProvider.notifier).selectGroup(serverId);
            }
          }
        }
        await db.markSyncOpCompleted(op);
      } on DioException catch (e) {
        final reason = e.response?.data is Map<String, dynamic>
            ? ((e.response!.data as Map<String, dynamic>)['message']?.toString() ??
                  'Server validation error')
            : (e.message ?? 'Network timeout');
        await db.markSyncOpFailed(op, reason);
      } on Object catch (e) {
        await db.markSyncOpFailed(op, e.toString());
      }
    }
  }

  Future<void> refreshGroupCaches(String groupId) async {
    final dio = ref.read(dioClientProvider);
    final db = ref.read(appDatabaseProvider);

    final responses = await Future.wait<Response<dynamic>>([
      dio.get<List<dynamic>>('/groups'),
      dio.get<Map<String, dynamic>>('/groups/$groupId/contributions/me'),
      dio.get<List<dynamic>>('/groups/$groupId/members'),
      dio.get<Map<String, dynamic>>('/groups/$groupId/contributions?limit=30'),
      dio.get<List<dynamic>>('/groups/$groupId/meetings'),
    ]);

    var rulesRaw = const <dynamic>[];
    try {
      final rulesRes = await dio.get<List<dynamic>>('/groups/$groupId/rules');
      rulesRaw = rulesRes.data ?? const <dynamic>[];
    } on Object {
      rulesRaw = const <dynamic>[];
    }

    final groupsJson = (responses[0].data as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    await db.upsertGroups(
      groupsJson
          .map(
            (g) => CachedGroupsCompanion.insert(
              id: g['id'] as String,
              name: g['name'] as String,
              currency: Value(g['currency'] as String? ?? 'KES'),
              enableLoans: Value(g['enableLoans'] as bool? ?? true),
              inviteCode: g['inviteCode'] as String? ?? '',
              myRole: g['myRole'] as String? ?? 'MEMBER',
              myMembershipId: g['myMembershipId'] as String? ?? '',
              memberCount: Value(g['memberCount'] as int? ?? 1),
              poolBalance: Value(g['poolBalance'] as String? ?? '0.00'),
              totalSavings: Value(g['totalSavings'] as String? ?? '0.00'),
              activeLoansPrincipal: Value(g['activeLoansPrincipal'] as String? ?? '0.00'),
              operatingExpenses: Value(g['operatingExpenses'] as String? ?? '0.00'),
              contributionAmount: Value(g['contributionAmount'] as String? ?? '1000.00'),
            ),
          )
          .toList(),
    );

    final rulesJson = rulesRaw.whereType<Map<String, dynamic>>().toList();
    await db.replaceRules(
      groupId,
      rulesJson.map((r) {
        final myStanding = r['myStanding'] as Map<String, dynamic>? ?? {};
        final pot = r['potSummary'] as Map<String, dynamic>? ?? {};
        return CachedRulesCompanion.insert(
          id: r['id'] as String,
          groupId: groupId,
          name: r['name'] as String? ?? 'Contribution',
          description: Value(r['description'] as String?),
          amount: r['amount']?.toString() ?? '0.00',
          frequency: Value(
            (r['frequencyLabel'] as String?)?.trim().isNotEmpty == true
                ? (r['frequencyLabel'] as String)
                : (r['frequency'] as String? ?? 'Monthly'),
          ),
          isMandatory: Value(r['isMandatory'] as bool? ?? true),
          isMerryGoRound: Value(r['isMerryGoRound'] as bool? ?? false),
          isOptInLocked: Value(r['isOptInLocked'] as bool? ?? false),
          isParticipating: Value(myStanding['isParticipating'] as bool? ?? true),
          myPeriodContributed: Value(myStanding['periodContributed']?.toString() ?? '0.00'),
          myTotalContributed: Value(myStanding['totalContributed']?.toString() ?? '0.00'),
          myStatus: Value(myStanding['status'] as String? ?? 'PENDING'),
          participantCount: Value(pot['participantCount'] as int? ?? 0),
          expectedPerRound: Value(pot['expectedPerRound']?.toString() ?? '0.00'),
          currentPeriodCollected: Value(pot['currentPeriodCollected']?.toString() ?? '0.00'),
          totalHands: Value(pot['totalHands'] as int? ?? (pot['participantCount'] as int? ?? 0)),
          dueDayOfMonth: Value(r['dueDayOfMonth'] as int?),
          gracePeriodDays: Value(r['gracePeriodDays'] as int? ?? 0),
          lateFineAmount: Value(r['lateFineAmount']?.toString() ?? '0.00'),
          whatsappSummary: Value(r['whatsappSummary']?.toString() ?? ''),
          memberContributionsJson: Value(jsonEncode(r['memberContributions'] ?? const <dynamic>[])),
          slotsJson: Value(jsonEncode(r['slots'] ?? const <dynamic>[])),
        );
      }).toList(),
    );

    final meJson = responses[1].data as Map<String, dynamic>? ?? {};
    await db.upsertMemberSummary(
      CachedMemberSummariesCompanion.insert(
        groupId: groupId,
        membershipId: meJson['membershipId'] as String? ?? '',
        currency: Value(meJson['currency'] as String? ?? 'KES'),
        savingsBalance: Value(meJson['savingsBalance'] as String? ?? '0.00'),
        welfareBalance: Value(meJson['welfareBalance'] as String? ?? '0.00'),
        totalEquity: Value(meJson['totalEquity'] as String? ?? '0.00'),
        activeLoanPrincipal: Value(meJson['activeLoanPrincipal'] as String? ?? '0.00'),
        unpaidFines: Value(meJson['unpaidFines'] as String? ?? '0.00'),
        monthlyContributionTarget: Value(
          meJson['monthlyContributionTarget'] as String? ?? '1000.00',
        ),
        currentMonthPaid: Value(meJson['currentMonthPaid'] as bool? ?? false),
        contributionStreakMonths: Value(meJson['contributionStreakMonths'] as int? ?? 0),
        nextDueDate: Value(meJson['nextDueDate'] as String? ?? ''),
        sparklineJson: Value(jsonEncode(meJson['sparkline'] ?? const <dynamic>[])),
        activeLoansJson: Value(jsonEncode(meJson['activeLoans'] ?? const <dynamic>[])),
      ),
    );

    final membersJson = (responses[2].data as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    await db.replaceMembers(
      groupId,
      membersJson.map((m) {
        final user = m['user'] as Map<String, dynamic>? ?? {};
        final balances = m['balances'] as Map<String, dynamic>? ?? {};
        return CachedMembersCompanion.insert(
          id: m['id'] as String,
          groupId: groupId,
          fullName: user['fullName'] as String? ?? 'Member',
          phone: user['phone'] as String? ?? '',
          role: m['roleLabel'] as String? ?? (m['role'] as String? ?? 'MEMBER'),
          savings: Value(balances['savings'] as String? ?? '0.00'),
          loanPrincipal: Value(balances['loanPrincipal'] as String? ?? '0.00'),
        );
      }).toList(),
    );

    final contribsBody = responses[3].data as Map<String, dynamic>? ?? {};
    final contribsItems = (contribsBody['items'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    await db.replaceSyncedContributions(
      groupId,
      contribsItems.map((c) {
        final mem = c['membership'] as Map<String, dynamic>? ?? {};
        final user = mem['user'] as Map<String, dynamic>? ?? {};
        final ruleMap = c['rule'] as Map<String, dynamic>?;
        return CachedContributionsCompanion.insert(
          id: c['id'] as String,
          groupId: groupId,
          memberName: user['fullName'] as String? ?? 'Member',
          category: ruleMap?['name'] as String? ?? (c['category'] as String? ?? 'MONTHLY_DUES'),
          amount: c['amount']?.toString() ?? '0.00',
          periodMonth: c['periodMonth'] as String? ?? currentPeriodMonth(),
          paymentMethod: c['paymentMethod'] as String? ?? 'MPESA',
          externalRef: Value(c['externalRef'] as String?),
          paidAt: DateTime.tryParse(c['paidAt']?.toString() ?? '') ?? DateTime.now(),
          syncStatus: const Value('synced'),
          idempotencyKey: c['id'] as String,
        );
      }).toList(),
    );

    final meetingsJson = (responses[4].data as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    await db.replaceSyncedMeetings(
      groupId,
      meetingsJson.map((mt) {
        final attList = (mt['attendances'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((a) {
              final mem = a['membership'] as Map<String, dynamic>? ?? {};
              final user = mem['user'] as Map<String, dynamic>? ?? {};
              return {
                'membershipId': a['membershipId'] ?? mem['id'] ?? '',
                'fullName': user['fullName'] ?? 'Member',
                'status': a['status'] ?? 'PRESENT',
                'notes': a['notes'],
              };
            })
            .toList();
        return CachedMeetingsCompanion.insert(
          id: mt['id'] as String,
          groupId: groupId,
          title: mt['title'] as String? ?? 'Chama Meeting',
          scheduledAt: DateTime.tryParse(mt['scheduledAt']?.toString() ?? '') ?? DateTime.now(),
          location: Value(mt['location'] as String?),
          minutes: Value(mt['minutes'] as String?),
          attendancesJson: Value(jsonEncode(attList)),
          syncStatus: const Value('synced'),
          idempotencyKey: mt['idempotencyKey'] as String? ?? (mt['id'] as String),
        );
      }).toList(),
    );
  }

  Future<void> queueManualContribution({
    required String groupId,
    required String membershipId,
    required String memberName,
    required String amount,
    required String category,
    required String paymentMethod,
    String? ruleId,
    String? externalRef,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final idemKey = generateUuidV4();
    final localId = 'local-$idemKey';
    final now = DateTime.now().toUtc();
    final period = currentPeriodMonth(now);

    final payload = {
      'idempotencyKey': idemKey,
      'membershipId': membershipId,
      if (ruleId != null && ruleId.isNotEmpty) 'ruleId': ruleId,
      'category': category,
      'amount': amount,
      'periodMonth': period,
      'paymentMethod': paymentMethod,
      if (externalRef != null && externalRef.trim().isNotEmpty) 'externalRef': externalRef.trim(),
      'paidAt': now.toIso8601String(),
    };

    await db.upsertLocalContribution(
      CachedContributionsCompanion.insert(
        id: localId,
        groupId: groupId,
        memberName: memberName,
        category: category,
        amount: amount,
        periodMonth: period,
        paymentMethod: paymentMethod,
        externalRef: Value(externalRef),
        paidAt: now,
        syncStatus: const Value('pending'),
        idempotencyKey: idemKey,
      ),
    );

    await db.enqueueSyncOp(
      PendingSyncOpsCompanion.insert(
        idempotencyKey: idemKey,
        groupId: groupId,
        entityType: 'CONTRIBUTION',
        localEntityId: localId,
        endpoint: '/groups/$groupId/contributions',
        httpMethod: 'POST',
        payloadJson: jsonEncode(payload),
      ),
    );

    final online =
        !ref.read(simulatedOfflineProvider) && (ref.read(isOnlineProvider).value ?? false);
    if (online) {
      await syncNow();
    }
  }

  Future<void> saveOfflineMeetingAttendance({
    required MeetingItem meeting,
    required String minutes,
    required List<Map<String, dynamic>> attendances,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final idemKey = generateUuidV4();
    final isLocalNewMeeting = meeting.id.startsWith('local-');

    await db.upsertLocalMeeting(
      CachedMeetingsCompanion(
        id: Value(meeting.id),
        groupId: Value(meeting.groupId),
        title: Value(meeting.title),
        scheduledAt: Value(meeting.scheduledAt),
        location: Value(meeting.location),
        minutes: Value(minutes),
        attendancesJson: Value(jsonEncode(attendances)),
        syncStatus: const Value('pending'),
        idempotencyKey: Value(meeting.idempotencyKey),
      ),
    );

    final apiAttendances = attendances
        .map(
          (a) => {
            'membershipId': a['membershipId'],
            'status': a['status'],
            if (a['notes'] != null && a['notes'].toString().isNotEmpty) 'notes': a['notes'],
          },
        )
        .toList();

    if (isLocalNewMeeting) {
      await db.enqueueSyncOp(
        PendingSyncOpsCompanion.insert(
          idempotencyKey: meeting.idempotencyKey,
          groupId: meeting.groupId,
          entityType: 'MEETING_CREATE',
          localEntityId: meeting.id,
          endpoint: '/groups/${meeting.groupId}/meetings',
          httpMethod: 'POST',
          payloadJson: jsonEncode({
            'idempotencyKey': meeting.idempotencyKey,
            'title': meeting.title,
            'scheduledAt': meeting.scheduledAt.toUtc().toIso8601String(),
            if (meeting.location != null) 'location': meeting.location,
            'minutes': minutes,
            'attendances': apiAttendances,
          }),
        ),
      );
    } else {
      await db.enqueueSyncOp(
        PendingSyncOpsCompanion.insert(
          idempotencyKey: idemKey,
          groupId: meeting.groupId,
          entityType: 'MEETING_ATTENDANCE',
          localEntityId: meeting.id,
          endpoint: '/groups/${meeting.groupId}/meetings/${meeting.id}/attendance',
          httpMethod: 'PUT',
          payloadJson: jsonEncode({
            'idempotencyKey': idemKey,
            'minutes': minutes,
            'attendances': apiAttendances,
          }),
        ),
      );
    }

    final online =
        !ref.read(simulatedOfflineProvider) && (ref.read(isOnlineProvider).value ?? false);
    if (online) {
      await syncNow();
    }
  }

  Future<void> createOfflineMeeting({
    required String groupId,
    required String title,
    required String location,
    required String minutes,
    required List<MemberItem> members,
    List<Map<String, dynamic>>? initialAttendances,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final idemKey = generateUuidV4();
    final localId = 'local-$idemKey';
    final now = DateTime.now().toUtc();

    final attendances =
        initialAttendances ??
        members
            .map(
              (m) => <String, dynamic>{
                'membershipId': m.id,
                'fullName': m.fullName,
                'status': 'PRESENT',
                'notes': null,
              },
            )
            .toList();

    await db.upsertLocalMeeting(
      CachedMeetingsCompanion.insert(
        id: localId,
        groupId: groupId,
        title: title,
        scheduledAt: now,
        location: Value(location.isEmpty ? null : location),
        minutes: Value(minutes),
        attendancesJson: Value(jsonEncode(attendances)),
        syncStatus: const Value('pending'),
        idempotencyKey: idemKey,
      ),
    );

    await db.enqueueSyncOp(
      PendingSyncOpsCompanion.insert(
        idempotencyKey: idemKey,
        groupId: groupId,
        entityType: 'MEETING_CREATE',
        localEntityId: localId,
        endpoint: '/groups/$groupId/meetings',
        httpMethod: 'POST',
        payloadJson: jsonEncode({
          'idempotencyKey': idemKey,
          'title': title,
          'scheduledAt': now.toIso8601String(),
          if (location.isNotEmpty) 'location': location,
          'minutes': minutes,
          'attendances': attendances
              .map((a) => {'membershipId': a['membershipId'], 'status': a['status']})
              .toList(),
        }),
      ),
    );

    final online =
        !ref.read(simulatedOfflineProvider) && (ref.read(isOnlineProvider).value ?? false);
    if (online) {
      await syncNow();
    }
  }
}
