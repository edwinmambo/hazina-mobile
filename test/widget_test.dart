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
}
