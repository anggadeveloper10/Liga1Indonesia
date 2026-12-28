// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:liga_indonesia/app.dart';
import 'package:liga_indonesia/providers/api_providers.dart';
import 'package:liga_indonesia/providers/app_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('profile preferences are saved locally', () async {
    final settings = AppSettings();
    await settings.toggleThemeMode();
    await settings.setNotificationsEnabled(false);
    await settings.toggleFavoriteClub('club-id');

    expect(settings.isDarkMode, isFalse);
    expect(settings.notificationsEnabled, isFalse);
    expect(settings.favoriteClubIds, contains('club-id'));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('dark_mode_enabled'), isFalse);
    expect(preferences.getBool('notifications_enabled'), isFalse);
    expect(preferences.getStringList('favorite_club_ids'), ['club-id']);
  });

  testWidgets('Fantasy is available from the main navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          competitionsProvider.overrideWith((ref) async => []),
          matchesProvider.overrideWith((ref, filter) async => []),
          standingsProvider.overrideWith((ref, competitionId) async => []),
          newsProvider.overrideWith((ref, filter) async => []),
          fantasyCatalogProvider.overrideWith((ref) async => []),
        ],
        child: const LigaIndonesiaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fantasy').first);
    await tester.pumpAndSettle();

    expect(find.text('Build Your Dream Team'), findsOneWidget);
  });
}
