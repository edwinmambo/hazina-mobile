import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPrefs extends Mock implements SharedPreferencesWithCache;

class _MockDio extends Mock implements Dio;

void main() {
  testWidgets('redirects unauthenticated users to Hazina Login screen with demo role chips', (
    tester,
  ) async {
    final prefs = _MockPrefs();
    final dio = _MockDio();
    final db = AppDatabase(NativeDatabase.memory());

    when(() => prefs.getString(any())).thenReturn(null);
    when(() => prefs.getBool(any())).thenReturn(false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          dioClientProvider.overrideWithValue(dio),
          networkHardwareOnlineProvider.overrideWith((_) => Stream.value(false)),
        ],
        child: const App(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Hazina'), findsOneWidget);
    expect(find.text('Sign in to your Chama'), findsOneWidget);
    expect(find.text('Otieno · TREASURER'), findsOneWidget);
    expect(find.text('Brian · Asst CHAIR'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });

  testWidgets('renders cached Member Home offline with Privacy Blur toggle and Sync badges', (
    tester,
  ) async {
    final prefs = _MockPrefs();
    final dio = _MockDio();
    final db = AppDatabase(NativeDatabase.memory());

    const groupId = '11111111-1111-4111-8111-111111111111';
    const membershipId = '22222222-2222-4222-8222-222222222222';

    final cachedProfile = jsonEncode({
      'user': {
        'id': '33333333-3333-4333-8333-333333333333',
        'email': 'treasurer@hazina.demo',
        'phone': '+254712000002',
        'fullName': 'Otieno Ochieng',
      },
      'memberships': [
        {
          'membershipId': membershipId,
          'groupId': groupId,
          'groupName': 'Kilimani Twende Chama',
          'currency': 'KES',
          'role': 'TREASURER',
          'inviteCode': 'HZN-TWENDE',
          'enableLoans': true,
        },
      ],
    });

    when(() => prefs.getString('theme_mode')).thenReturn(null);
    when(() => prefs.getString('hazina_cached_profile_v1')).thenReturn(cachedProfile);
    when(() => prefs.getString('hazina_active_group_v1')).thenReturn(groupId);
    when(() => prefs.getBool('hazina_privacy_blur')).thenReturn(false);
    when(() => prefs.setBool(any(), any())).thenAnswer((_) async {});

    await tester.runAsync(() async {
      await db.upsertMemberSummary(
        CachedMemberSummariesCompanion.insert(
          groupId: groupId,
          membershipId: membershipId,
          savingsBalance: const Value('40000.00'),
          welfareBalance: const Value('8000.00'),
          totalEquity: const Value('48000.00'),
          activeLoanPrincipal: const Value('15000.00'),
          contributionStreakMonths: const Value(3),
          nextDueDate: const Value('2027-01-05'),
        ),
      );

      await db.upsertLocalContribution(
        CachedContributionsCompanion.insert(
          id: 'local-pending-1',
          groupId: groupId,
          memberName: 'Kamau Njoroge',
          category: 'MONTHLY_DUES',
          amount: '5000.00',
          periodMonth: '2026-12',
          paymentMethod: 'CASH',
          paidAt: DateTime.utc(2026, 12, 28),
          syncStatus: const Value('pending'),
          idempotencyKey: 'idem-pending-1',
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          dioClientProvider.overrideWithValue(dio),
          networkHardwareOnlineProvider.overrideWith((_) => Stream.value(false)),
          isOnlineProvider.overrideWith((_) => Stream.value(false)),
        ],
        child: const App(),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Kilimani Twende Chama'), findsOneWidget);
    expect(find.text('KES 48,000.00'), findsOneWidget);
    expect(find.text('Active Loan Principal'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.textContaining('Offline mode'), findsOneWidget);

    // Tap Privacy Blur eye icon and verify KES amounts are masked
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.text('KES 48,000.00'), findsNothing);
    expect(find.text('KES •••,•••.••'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });

  testWidgets(
    'renders transparent Chama Contribution Pots and hides Loans when enableLoans is false',
    (tester) async {
      final prefs = _MockPrefs();
      final dio = _MockDio();
      final db = AppDatabase(NativeDatabase.memory());

      const groupId = '44444444-4444-4444-8444-444444444444';
      const membershipId = '55555555-5555-4555-8555-555555555555';

      final cachedProfile = jsonEncode({
        'user': {
          'id': '66666666-6666-4666-8666-666666666666',
          'email': 'kamau@hazina.demo',
          'phone': '+254712000004',
          'fullName': 'Kamau Njoroge',
        },
        'memberships': [
          {
            'membershipId': membershipId,
            'groupId': groupId,
            'groupName': 'Wamuyu Cousins Chama',
            'currency': 'KES',
            'role': 'MEMBER',
            'isAssistant': false,
            'enableLoans': false,
            'inviteCode': 'HZN-COUSINS',
          },
        ],
      });

      when(() => prefs.getString('theme_mode')).thenReturn(null);
      when(() => prefs.getString('hazina_cached_profile_v1')).thenReturn(cachedProfile);
      when(() => prefs.getString('hazina_active_group_v1')).thenReturn(groupId);
      when(() => prefs.getBool('hazina_privacy_blur')).thenReturn(false);

      await tester.runAsync(() async {
        await db.replaceRules(groupId, [
          CachedRulesCompanion.insert(
            id: 'rule-mgr-1',
            groupId: groupId,
            name: 'Cousins Monthly Merry-Go-Round',
            amount: '1000.00',
            frequency: const Value('MONTHLY'),
            isMandatory: const Value(false),
            isMerryGoRound: const Value(true),
            isParticipating: const Value(true),
            myPeriodContributed: const Value('1000.00'),
            myTotalContributed: const Value('2000.00'),
            myStatus: const Value('PAID'),
            participantCount: const Value(10),
            expectedPerRound: const Value('10000.00'),
            currentPeriodCollected: const Value('7000.00'),
            memberContributionsJson: Value(
              jsonEncode([
                {
                  'membershipId': membershipId,
                  'fullName': 'Kamau Njoroge',
                  'isMe': true,
                  'periodPaid': '1000.00',
                  'totalPaid': '2000.00',
                  'status': 'PAID',
                },
                {
                  'membershipId': 'peer-2',
                  'fullName': 'Wanjiku Muthoni',
                  'isMe': false,
                  'periodPaid': '1000.00',
                  'totalPaid': '2000.00',
                  'status': 'PAID',
                },
              ]),
            ),
          ),
        ]);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            dioClientProvider.overrideWithValue(dio),
            networkHardwareOnlineProvider.overrideWith((_) => Stream.value(false)),
            isOnlineProvider.overrideWith((_) => Stream.value(false)),
          ],
          child: const App(),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Wamuyu Cousins Chama'), findsOneWidget);
      expect(find.text('Cousins Monthly Merry-Go-Round'), findsOneWidget);
      expect(find.text('Active Loan Principal'), findsNothing);

      // Tap pot card to inspect peer contributions
      await tester.tap(find.text('Cousins Monthly Merry-Go-Round'));
      await tester.pumpAndSettle();

      expect(find.text('Members’ Contributions Towards This Pot'), findsOneWidget);
      expect(find.text('Wanjiku Muthoni'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );
}
