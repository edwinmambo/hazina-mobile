import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'privacy_controller.g.dart';

@Riverpod(keepAlive: true)
class PrivacyBlurController extends _$PrivacyBlurController {
  static const _storageKey = 'hazina_privacy_blur';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_storageKey) ?? false;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_storageKey, next);
  }
}
