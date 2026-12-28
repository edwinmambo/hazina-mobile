import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'prefs_provider.g.dart';

@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in ProviderScope');
}
