import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/core/storage/secure_storage.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_controller.g.dart';

class AppLockState {
  const new({
    this.enabled = false,
    this.biometricEnabled = true,
    this.isLocked = false,
    this.hasPin = false,
    this.errorMessage,
  });

  final bool enabled;
  final bool biometricEnabled;
  final bool isLocked;
  final bool hasPin;
  final String? errorMessage;

  AppLockState copyWith({
    bool? enabled,
    bool? biometricEnabled,
    bool? isLocked,
    bool? hasPin,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppLockState(
      enabled: enabled ?? this.enabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      isLocked: isLocked ?? this.isLocked,
      hasPin: hasPin ?? this.hasPin,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

@Riverpod(keepAlive: true)
class AppLockController extends _$AppLockController {
  static String _enabledKey(String userId) => 'hazina_lock_enabled_$userId';
  static String _bioKey(String userId) => 'hazina_lock_bio_$userId';
  static String _pinStorageKey(String userId) => 'hazina_quick_pin_$userId';

  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  AppLockState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final userId = ref.watch(authControllerProvider).user?.id;
    if (userId == null || userId.isEmpty) {
      return const AppLockState();
    }
    final enabled = prefs.getBool(_enabledKey(userId)) ?? false;
    final bio = prefs.getBool(_bioKey(userId)) ?? true;
    return AppLockState(
      enabled: enabled,
      biometricEnabled: bio,
      hasPin: enabled,
      isLocked: enabled,
    );
  }

  Future<bool> canCheckBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } on Object {
      return false;
    }
  }

  Future<void> enableWithPin(String pin, {bool useBiometrics = true}) async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null || userId.isEmpty) return;

    final secure = ref.read(secureStorageProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    await secure.write(key: _pinStorageKey(userId), value: pin);
    await prefs.setBool(_enabledKey(userId), true);
    await prefs.setBool(_bioKey(userId), useBiometrics);

    if (!ref.mounted) return;
    state = AppLockState(enabled: true, biometricEnabled: useBiometrics, hasPin: true);
  }

  Future<void> setBiometricPreference(bool useBiometrics) async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null || userId.isEmpty) return;
    await ref.read(sharedPreferencesProvider).setBool(_bioKey(userId), useBiometrics);
    if (!ref.mounted) return;
    state = state.copyWith(biometricEnabled: useBiometrics);
  }

  Future<void> disableLock() async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null || userId.isEmpty) return;

    final secure = ref.read(secureStorageProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    await secure.delete(key: _pinStorageKey(userId));
    await prefs.setBool(_enabledKey(userId), false);

    if (!ref.mounted) return;
    state = const AppLockState();
  }

  void lockNow() {
    if (!state.enabled) return;
    state = state.copyWith(isLocked: true, clearError: true);
  }

  Future<bool> unlockWithBiometrics() async {
    if (!state.enabled || !state.biometricEnabled) return false;
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: 'Unlock your Hazina Chama balances',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (!ref.mounted) return false;
      if (ok) {
        state = state.copyWith(isLocked: false, clearError: true);
        return true;
      }
      return false;
    } on Object {
      return false;
    }
  }

  Future<bool> verifyPin(String enteredPin) async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null || userId.isEmpty) return false;

    final saved = await ref.read(secureStorageProvider).read(key: _pinStorageKey(userId));
    if (!ref.mounted) return false;
    if (saved == null || saved == enteredPin) {
      state = state.copyWith(isLocked: false, clearError: true);
      return true;
    }
    state = state.copyWith(errorMessage: 'Incorrect 4-digit PIN. Try again.');
    return false;
  }
}
