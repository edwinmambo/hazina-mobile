import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/storage/prefs_provider.dart';
import 'package:flutter_starter/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPrefs extends Mock implements SharedPreferencesWithCache;

void main() {
  testWidgets('renders home screen', (tester) async {
    final prefs = _MockPrefs();
    when(() => prefs.getString('theme_mode')).thenReturn(null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Flutter Starter'), findsOneWidget);
    expect(find.text('Ready to build'), findsOneWidget);
  });
}
