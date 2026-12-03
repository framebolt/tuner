import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:tuner_app/l10n/app_localizations.dart';
import 'package:tuner_app/main.dart';
import 'package:tuner_app/utils/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppSettings settings;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    settings = AppSettings();
    await settings.init();
  });

  testWidgets('TunerApp builds correctly', (WidgetTester tester) async {
    await tester.pumpWidget(TunerApp(settings: settings));
    await tester.pumpAndSettle();

    // Check that the app loads with guitar screen by default
    // NavigationBar shows labels, so we check for the tab bar items
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Guitar'), findsAtLeastNWidgets(1));
    expect(find.text('Flute'), findsAtLeastNWidgets(1));
    expect(find.text('Settings'), findsAtLeastNWidgets(1));
  });

  testWidgets('Navigation between tabs works', (WidgetTester tester) async {
    await tester.pumpWidget(TunerApp(settings: settings));
    await tester.pumpAndSettle();

    // Tap Flute tab (find the NavigationDestination)
    await tester.tap(find.byIcon(Icons.music_video_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Flute'), findsAtLeastNWidgets(1));

    // Tap Settings tab
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsAtLeastNWidgets(1));

    // Tap Guitar tab
    await tester.tap(find.byIcon(Icons.music_note_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Guitar'), findsAtLeastNWidgets(1));
  });

  testWidgets('Settings screen shows options', (WidgetTester tester) async {
    await tester.pumpWidget(TunerApp(settings: settings));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    // Just verify the settings screen opens with an app bar
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Settings'), findsAtLeastNWidgets(1));
    // Check for at least one interactive element
    expect(find.byType(ListView), findsOneWidget);
  });
}