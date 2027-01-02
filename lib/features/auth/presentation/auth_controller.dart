import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_starter/core/database/app_database.dart';
import 'package:flutter_starter/core/network/dio_client.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';
import 'package:flutter_starter/features/auth/domain/auth_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  static const _profileKey = 'hazina_cached_profile_v1';
  static const _legacyActiveGroupKey = 'hazina_active_group_v1';

  static String _userActiveGroupKey(String userId) => 'hazina_active_group_$userId';

  @override
  AuthSessionState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return AuthSessionState.unauthenticated;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final userMap = decoded['user'] as Map<String, dynamic>?;
      final list = (decoded['memberships'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MobileMembership.fromJson)
          .toList();
      if (userMap == null) {
        return AuthSessionState.unauthenticated;
      }
      final user = MobileUserProfile.fromJson(userMap);
      final savedGroup =
          prefs.getString(_userActiveGroupKey(user.id)) ?? prefs.getString(_legacyActiveGroupKey);
      final validGroup = list.any((m) => m.groupId == savedGroup)
          ? savedGroup
          : (list.isNotEmpty ? list.first.groupId : null);

      return AuthSessionState(user: user, memberships: list, activeGroupId: validGroup);
    } on Object {
      return AuthSessionState.unauthenticated;
    }
  }

  Future<bool> login({required String identifier, required String password}) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'identifier': identifier.trim(), 'password': password},
      );
      if (!ref.mounted) return false;
      final data = res.data;
      if (data == null) {
        state = state.copyWith(isBusy: false, errorMessage: 'Empty server response');
        return false;
      }
      await _persistAuthResponse(data);
      return true;
    } on DioException catch (e) {
      if (!ref.mounted) return false;
      final msg = _extractErrorMessage(e, 'Invalid email/phone or password');
      state = state.copyWith(isBusy: false, errorMessage: msg);
      return false;
    } on Object {
      if (!ref.mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: 'Could not reach Hazina server');
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? inviteCode,
    String preferredChannel = 'WHATSAPP',
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
          'preferredChannel': preferredChannel,
          if (inviteCode != null && inviteCode.trim().isNotEmpty) 'inviteCode': inviteCode.trim(),
        },
      );
      if (!ref.mounted) return false;
      final data = res.data;
      if (data == null) {
        state = state.copyWith(isBusy: false, errorMessage: 'Empty server response');
        return false;
      }
      await _persistAuthResponse(data);
      return true;
    } on DioException catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        isBusy: false,
        errorMessage: _extractErrorMessage(e, 'Registration failed'),
      );
      return false;
    } on Object {
      if (!ref.mounted) return false;
      state = state.copyWith(isBusy: false, errorMessage: 'Registration failed');
      return false;
    }
  }

  Future<bool> signInWithGoogle({
    String? idToken,
    String? email,
    String? fullName,
    String? phone,
    String? inviteCode,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post<Map<String, dynamic>>(
        '/auth/google',
        data: {
          if (idToken != null && idToken.trim().isNotEmpty) 'idToken': idToken.trim(),
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          if (fullName != null && fullName.trim().isNotEmpty) 'fullName': fullName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (inviteCode != null && inviteCode.trim().isNotEmpty) 'inviteCode': inviteCode.trim(),
        },
      );
      if (!ref.mounted) return false;
      final data = res.data;
      if (data == null) {
        state = state.copyWith(isBusy: false, errorMessage: 'Empty server response');
        return false;
      }
      await _persistAuthResponse(data);
      return true;
    } on DioException catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        isBusy: false,
        errorMessage: _extractErrorMessage(e, 'Google sign-in failed — check server connection'),
      );
      return false;
    } on Object {
      if (!ref.mounted) return false;
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Could not reach Hazina server for Google sign-in',
      );
      return false;
    }
  }

  Future<void> selectGroup(String groupId) async {
    state = state.copyWith(activeGroupId: groupId);
    final prefs = ref.read(sharedPreferencesProvider);
    final uid = state.user?.id;
    if (uid != null && uid.isNotEmpty) {
      await prefs.setString(_userActiveGroupKey(uid), groupId);
    } else {
      await prefs.setString(_legacyActiveGroupKey, groupId);
    }
  }

  Future<void> addLocalCreatedMembership(MobileMembership membership) async {
    final user = state.user;
    if (user == null) return;
    final nextList = [
      ...state.memberships.where((m) => m.groupId != membership.groupId),
      membership,
    ];
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _profileKey,
      jsonEncode({'user': user.toJson(), 'memberships': nextList.map((m) => m.toJson()).toList()}),
    );
    await prefs.setString(_userActiveGroupKey(user.id), membership.groupId);
    if (!ref.mounted) return;
    state = AuthSessionState(user: user, memberships: nextList, activeGroupId: membership.groupId);
  }

  Future<bool> joinGroupByCode(String inviteCode) async {
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post<Map<String, dynamic>>(
        '/groups/join',
        data: {'inviteCode': inviteCode.trim()},
      );
      await refreshMemberships();
      final joinedGroupId = res.data?['group'] is Map<String, dynamic>
          ? (res.data!['group'] as Map<String, dynamic>)['id'] as String?
          : null;
      if (joinedGroupId != null && joinedGroupId.isNotEmpty) {
        await selectGroup(joinedGroupId);
      }
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> updatePreferredChannel(String channel) async {
    final user = state.user;
    if (user == null) return false;
    try {
      final dio = ref.read(dioClientProvider);
      await dio.patch<Map<String, dynamic>>(
        '/auth/me/preferences',
        data: {'preferredChannel': channel},
      );
      if (!ref.mounted) return false;
      final updatedUser = user.copyWith(preferredChannel: channel);
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        _profileKey,
        jsonEncode({
          'user': updatedUser.toJson(),
          'memberships': state.memberships.map((m) => m.toJson()).toList(),
        }),
      );
      if (!ref.mounted) return false;
      state = state.copyWith(user: updatedUser);
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> refreshMemberships() async {
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get<Map<String, dynamic>>('/auth/me');
      if (!ref.mounted) return;
      final data = res.data;
      if (data == null) return;

      final user = MobileUserProfile.fromJson(data['user'] as Map<String, dynamic>);
      final list = (data['memberships'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MobileMembership.fromJson)
          .toList();

      final currentGroup = state.activeGroupId;
      final activeId = list.any((m) => m.groupId == currentGroup)
          ? currentGroup
          : (list.isNotEmpty ? list.first.groupId : null);

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        _profileKey,
        jsonEncode({'user': user.toJson(), 'memberships': list.map((m) => m.toJson()).toList()}),
      );
      if (activeId != null) {
        await prefs.setString(_userActiveGroupKey(user.id), activeId);
      }
      if (!ref.mounted) return;
      state = AuthSessionState(user: user, memberships: list, activeGroupId: activeId);
    } on Object {
      // Keep offline cached memberships intact when offline
    }
  }

  Future<void> logout() async {
    final secure = ref.read(secureStorageProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final db = ref.read(appDatabaseProvider);

    await secure.delete(key: TokenStorageKeys.accessToken);
    await secure.delete(key: TokenStorageKeys.refreshToken);
    await prefs.remove(_profileKey);
    await db.clearAllCaches();
    if (!ref.mounted) return;
    state = AuthSessionState.unauthenticated;
  }

  Future<void> _persistAuthResponse(Map<String, dynamic> data) async {
    final secure = ref.read(secureStorageProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final db = ref.read(appDatabaseProvider);

    final accessToken = data['accessToken'] as String? ?? '';
    final refreshToken = data['refreshToken'] as String? ?? '';
    final user = MobileUserProfile.fromJson(data['user'] as Map<String, dynamic>);
    final list = (data['memberships'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MobileMembership.fromJson)
        .toList();

    final previousUserId = state.user?.id;
    if (previousUserId != null && previousUserId != user.id) {
      await db.clearAllCaches();
    }

    await secure.write(key: TokenStorageKeys.accessToken, value: accessToken);
    await secure.write(key: TokenStorageKeys.refreshToken, value: refreshToken);

    final savedUserGroup = prefs.getString(_userActiveGroupKey(user.id));
    final activeGroupId = list.any((m) => m.groupId == savedUserGroup)
        ? savedUserGroup
        : (list.isNotEmpty ? list.first.groupId : null);
    await prefs.setString(
      _profileKey,
      jsonEncode({'user': user.toJson(), 'memberships': list.map((m) => m.toJson()).toList()}),
    );
    if (activeGroupId != null) {
      await prefs.setString(_userActiveGroupKey(user.id), activeGroupId);
    }

    if (!ref.mounted) return;
    state = AuthSessionState(user: user, memberships: list, activeGroupId: activeGroupId);
  }

  String _extractErrorMessage(DioException err, String fallback) {
    final data = err.response?.data;
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return fallback;
  }
}
