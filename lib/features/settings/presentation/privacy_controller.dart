import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/features/auth/presentation/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'privacy_controller.g.dart';

/// User-scoped Privacy Blur state: tied to the signed-in user's ID so switching
/// accounts gives each user their own privacy preference (while device-level
/// settings like ThemeMode remain shared across the application).
@Riverpod(keepAlive: true)
class PrivacyBlurController extends _$PrivacyBlurController {
  String _keyForUser(String? userId) =>
      userId != null && userId.isNotEmpty ? 'hazina_privacy_blur_$userId' : 'hazina_privacy_blur';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
    return prefs.getBool(_keyForUser(userId)) ?? false;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    final userId = ref.read(authControllerProvider).user?.id;
    await prefs.setBool(_keyForUser(userId), next);
  }
}
