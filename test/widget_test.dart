import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/features/setup/presentation/chama_onboarding_settings_screen.dart';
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
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Hazina'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Create Free Account'), findsOneWidget);
    expect(find.text('Sign In with Email or Phone'), findsOneWidget);

    // Expand Quick Demo Accounts and verify role chips appear
    await tester.ensureVisible(find.text('Quick Demo Accounts'));
    await tester.tap(find.text('Quick Demo Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Otieno · TREASURER'), findsOneWidget);
    expect(find.text('Brian · Asst CHAIR'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });

  testWidgets('renders cached Member Home offline with Privacy Blur toggle and Sync badges', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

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

    when(() => prefs.getString(any())).thenReturn(null);
    when(() => prefs.getString('hazina_cached_profile_v1')).thenReturn(cachedProfile);
    when(() => prefs.getString('hazina_active_group_33333333-3333-4333-8333-333333333333'))
        .thenReturn(groupId);
    when(() => prefs.getBool(any())).thenReturn(false);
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
          periodMonth: currentPeriodMonth(),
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
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Kilimani Twende Chama'), findsOneWidget);
    expect(find.text('KES 48,000.00'), findsOneWidget);
    expect(find.text('Treasurer Telemetry'), findsOneWidget);
    expect(find.text('Active Loan Principal'), findsOneWidget);
    expect(find.text('Sending...'), findsOneWidget);
    expect(find.text('Synced'), findsNothing);
    expect(find.textContaining('Offline mode'), findsOneWidget);

    // Tap MySafaricom-style inline Hide toggle on Hero card -> applies ImageFiltered Gaussian blur (no dots!)
    await tester.tap(find.text('Hide'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));

    expect(find.text('Show'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsWidgets);
    expect(find.text('KES •••,•••.••'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await db.close();
  });

  testWidgets(
    'renders Stitch circular pot ring, navigates to Pot Transparency screen, and hides Loans when enableLoans is false',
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
            'groupName': 'Umoja Family Group',
            'currency': 'KES',
            'role': 'MEMBER',
            'isAssistant': false,
            'enableLoans': false,
            'inviteCode': 'HZN-UMOJA',
          },
        ],
      });

      when(() => prefs.getString(any())).thenReturn(null);
      when(() => prefs.getString('hazina_cached_profile_v1')).thenReturn(cachedProfile);
      when(() => prefs.getString('hazina_active_group_66666666-6666-4666-8666-666666666666'))
          .thenReturn(groupId);
      when(() => prefs.getBool(any())).thenReturn(false);

      await tester.runAsync(() async {
        await db.replaceRules(groupId, [
          CachedRulesCompanion.insert(
            id: 'rule-mgr-1',
            groupId: groupId,
            name: 'Monthly Rotational Pot',
            amount: '1000.00',
            frequency: const Value('Monthly'),
            isMandatory: const Value(false),
            isMerryGoRound: const Value(true),
            isParticipating: const Value(true),
            myPeriodContributed: const Value('1000.00'),
            myTotalContributed: const Value('2000.00'),
            myStatus: const Value('PAID'),
            participantCount: const Value(10),
            expectedPerRound: const Value('10000.00'),
            currentPeriodCollected: const Value('8000.00'),
            memberContributionsJson: Value(
              jsonEncode([
                {
                  'membershipId': membershipId,
                  'fullName': 'Kamau Njoroge',
                  'role': 'MEMBER',
                  'isMe': true,
                  'periodPaid': '1000.00',
                  'totalPaid': '2000.00',
                  'status': 'PAID',
                },
                {
                  'membershipId': 'peer-2',
                  'fullName': 'Wanjiku Muthoni',
                  'role': 'CHAIR',
                  'isMe': false,
                  'handsCount': 2,
                  'periodExpected': '2000.00',
                  'periodPaid': '2000.00',
                  'totalPaid': '4000.00',
                  'status': 'PAID',
                },
              ]),
            ),
            dueDayOfMonth: const Value(5),
            gracePeriodDays: const Value(3),
            lateFineAmount: const Value('200.00'),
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
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Umoja Family Group'), findsOneWidget);
      expect(find.text('Monthly Rotational Pot'), findsOneWidget);
      expect(find.text('Savings only'), findsOneWidget);
      expect(find.text('Active Loan Principal'), findsNothing);

      // Tap pot card to open dedicated Stitch PotTransparencyTurnsScreen
      await tester.tap(find.text('Monthly Rotational Pot'));
      await tester.pumpAndSettle();

      expect(find.text('Member Contributions'), findsOneWidget);
      // Normal MEMBER does not see Treasurer's Copy WhatsApp button or Chair's bottom tab
      expect(find.text('Copy WhatsApp'), findsNothing);
      expect(find.text('Chair'), findsNothing);
      expect(find.textContaining('2x Hands'), findsOneWidget);
      expect(find.textContaining('Due day 5 · 3d grace'), findsOneWidget);
      expect(find.textContaining('Wanjiku Muthoni'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );

  testWidgets(
    'starts generic Chama Onboarding completely blank with unlimited frequency presets and Custom schedule builder',
    (tester) async {
      final prefs = _MockPrefs();
      final dio = _MockDio();
      final db = AppDatabase(NativeDatabase.memory());

      await tester.binding.setSurfaceSize(const Size(390, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      when(() => prefs.getString(any())).thenReturn(null);
      when(() => prefs.getBool(any())).thenReturn(false);
      when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
      when(() => dio.post<Map<String, dynamic>>(any(), data: any(named: 'data'))).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/groups'),
          type: DioExceptionType.connectionError,
          message: 'Offline mode test',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
            dioClientProvider.overrideWithValue(dio),
            networkHardwareOnlineProvider.overrideWith((_) => Stream.value(false)),
          ],
          child: const MaterialApp(home: ChamaOnboardingSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Set Up Your Chama'), findsOneWidget);

      // Step 1: Enter Chama Name and continue to Step 2 (Contribution Pots)
      await tester.enterText(
        find.widgetWithText(TextField, 'Chama Name'),
        'Kilimani Builders Chama',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Verify unlimited frequency presets & Custom schedule builder
      expect(find.text('Thrice / Month'), findsOneWidget);
      expect(find.text('Half-Yearly'), findsOneWidget);
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Ad-Hoc'), findsOneWidget);
      expect(find.text('Custom...'), findsOneWidget);

      await tester.ensureVisible(find.text('Custom...'));
      await tester.tap(find.text('Custom...'));
      await tester.pumpAndSettle();
      expect(find.text('Custom Schedule Pattern'), findsOneWidget);

      // Step 2 -> Step 3 -> Step 4 (Review & Create)
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Create Chama offline from Step 4 Review screen
      await tester.tap(find.text('Create Chama'));
      await tester.pumpAndSettle();

      expect(find.text('Kilimani Builders Chama is Ready!'), findsOneWidget);
      final outbox = await db.select(db.pendingSyncOps).get();
      expect(outbox.any((op) => op.entityType == 'GROUP_CREATE'), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );
}
