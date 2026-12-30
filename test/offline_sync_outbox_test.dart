import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/sync/sync_controller.dart';
import 'package:flutter_starter/core/utils/connectivity_provider.dart';
import 'package:flutter_starter/core/utils/formatters.dart';
import 'package:flutter_starter/core/utils/mpesa_sms_parser.dart';
import 'package:flutter_starter/core/utils/whatsapp_launcher.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPrefs extends Mock implements SharedPreferencesWithCache;

class _MockDio extends Mock implements Dio;

void main() {
  group('Formatters & UUID Idempotency Keys', () {
    test('generates valid RFC-4122 v4 UUIDs and formats KES with privacy blur', () {
      final k1 = generateUuidV4();
      final k2 = generateUuidV4();
      final uuidV4Regex = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      expect(uuidV4Regex.hasMatch(k1), isTrue);
      expect(k1, isNot(equals(k2)));

      expect(formatKes('125400.5'), equals('KES 125,400.50'));
      expect(formatKes('125400.5', blurred: true), equals('KES •••,•••.••'));
    });

    test('MpesaSmsParser extracts receipt & amount while stripping personal M-Pesa balance', () {
      const sms =
          'SKM492ABCD Confirmed. Ksh2,000.00 sent to GRACE WANJIKU 0712345678 on 30/12/26 at 10:15 AM. New M-Pesa balance is Ksh45,200.00. Transaction cost, Ksh23.00.';
      final parsed = MpesaSmsParser.parse(sms);
      expect(parsed, isNotNull);
      expect(parsed!.receiptCode, equals('SKM492ABCD'));
      expect(parsed.amount, equals('2000.00'));
      expect(parsed.counterpartyName, equals('GRACE WANJIKU'));
      expect(parsed.counterpartyPhone, equals('0712345678'));
      expect(parsed.hadPersonalBalanceStripped, isTrue);

      final stripped = MpesaSmsParser.stripPersonalBalance(sms);
      expect(stripped.contains('45,200'), isFalse);
      expect(stripped.contains('[balance hidden]'), isTrue);
    });

    test('HazinaExternalLauncher normalizes Kenyan phones for WhatsApp deep links', () {
      expect(HazinaExternalLauncher.normalizeKenyaPhoneDigits('0712 345 678'), '254712345678');
      expect(HazinaExternalLauncher.normalizeKenyaPhoneDigits('+254 110 222 333'), '254110222333');
      expect(HazinaExternalLauncher.normalizeKenyaPhoneDigits('722111222'), '254722111222');
    });

    test('MobileMembership honors extraRoles and customPermissions for multi-role members', () {
      final leader = MobileMembership.fromJson({
        'membershipId': 'm1',
        'groupId': 'g1',
        'groupName': 'Small Friends Chama',
        'currency': 'KES',
        'role': 'MEMBER',
        'extraRoles': ['SECRETARY'],
        'customRoleId': 'cr1',
        'customRoleName': 'Group Leader',
        'customPermissions': ['MANAGE_FINANCES', 'RECORD_MEETINGS'],
        'inviteCode': 'HZN-SMALL',
      });
      expect(leader.isChair, isFalse);
      expect(leader.isTreasurer, isTrue);
      expect(leader.isSecretary, isTrue);
      expect(leader.displayRole, equals('Group Leader + SECRETARY'));
    });
  });

  group('Drift Offline Outbox & SyncController', () {
    test('queues offline contributions & meeting attendance with UUID keys and flushes FIFO on reconnect', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final prefs = _MockPrefs();
      final dio = _MockDio();

      const groupId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
      const membershipId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

      final profileJson = jsonEncode({
        'user': {
          'id': 'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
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

      when(() => prefs.getString('hazina_cached_profile_v1')).thenReturn(profileJson);
      when(() => prefs.getString('hazina_active_group_v1')).thenReturn(groupId);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          dioClientProvider.overrideWithValue(dio),
          networkHardwareOnlineProvider.overrideWith((_) => Stream.value(true)),
        ],
      );

      final sub = container.listen(isOnlineProvider, (_, _) {});

      try {
        // 1. Go offline via SimulatedOffline
        container.read(simulatedOfflineProvider.notifier).enableOfflineSimulation();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final syncNotifier = container.read(syncControllerProvider.notifier);

        // 2. Queue offline cash contribution & offline meeting
        await syncNotifier.queueManualContribution(
          groupId: groupId,
          membershipId: membershipId,
          memberName: 'Kamau Njoroge',
          amount: '5000.00',
          category: 'MONTHLY_DUES',
          paymentMethod: 'CASH',
          externalRef: 'CASH-01',
        );

        await syncNotifier.createOfflineMeeting(
          groupId: groupId,
          title: 'Offline Village Sitting',
          location: 'Community Hall',
          minutes: 'Recorded without internet signal.',
          members: const [],
        );

        final queuedBefore = await db.getOutboxQueue();
        expect(queuedBefore.length, equals(2));
        expect(queuedBefore[0].entityType, equals('CONTRIBUTION'));
        expect(queuedBefore[1].entityType, equals('MEETING_CREATE'));

        final contribsBefore = await db.watchContributions(groupId).first;
        expect(contribsBefore.first.syncStatus, equals('pending'));

        verifyNever(() => dio.post<dynamic>(any(), data: any(named: 'data')));

        // 3. Stub Dio responses for outbox flush + cache refresh
        when(() => dio.post<dynamic>(any(), data: any(named: 'data'))).thenAnswer(
          (inv) async => Response<dynamic>(
            requestOptions: RequestOptions(path: inv.positionalArguments[0] as String),
            statusCode: 201,
            data: const <String, dynamic>{'ok': true},
          ),
        );

        when(() => dio.get<List<dynamic>>('/groups')).thenAnswer(
          (_) async => Response<List<dynamic>>(
            requestOptions: RequestOptions(path: '/groups'),
            statusCode: 200,
            data: const <dynamic>[],
          ),
        );
        when(() => dio.get<Map<String, dynamic>>('/groups/$groupId/contributions/me')).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/groups/$groupId/contributions/me'),
            statusCode: 200,
            data: const <String, dynamic>{
              'membershipId': membershipId,
              'savingsBalance': '45000.00',
              'totalEquity': '53000.00',
            },
          ),
        );
        when(() => dio.get<List<dynamic>>('/groups/$groupId/members')).thenAnswer(
          (_) async => Response<List<dynamic>>(
            requestOptions: RequestOptions(path: '/groups/$groupId/members'),
            statusCode: 200,
            data: const <dynamic>[],
          ),
        );
        when(() => dio.get<Map<String, dynamic>>('/groups/$groupId/contributions?limit=30'))
            .thenAnswer(
              (_) async => Response<Map<String, dynamic>>(
                requestOptions: RequestOptions(path: '/groups/$groupId/contributions?limit=30'),
                statusCode: 200,
                data: const <String, dynamic>{'items': <dynamic>[]},
              ),
            );
        when(() => dio.get<List<dynamic>>('/groups/$groupId/meetings')).thenAnswer(
          (_) async => Response<List<dynamic>>(
            requestOptions: RequestOptions(path: '/groups/$groupId/meetings'),
            statusCode: 200,
            data: const <dynamic>[],
          ),
        );

        // 4. Reconnect & run syncNow -> outbox drains to 0!
        container.read(simulatedOfflineProvider.notifier).disableOfflineSimulation();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await syncNotifier.syncNow();

        final queuedAfter = await db.getOutboxQueue();
        expect(queuedAfter, isEmpty);
        verify(() => dio.post<dynamic>('/groups/$groupId/contributions', data: any(named: 'data')))
            .called(1);
        verify(() => dio.post<dynamic>('/groups/$groupId/meetings', data: any(named: 'data')))
            .called(1);
      } finally {
        sub.close();
        container.dispose();
        await db.close();
      }
    });
  });
}
