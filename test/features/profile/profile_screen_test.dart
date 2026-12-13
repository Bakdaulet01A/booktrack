import 'package:booktrack/features/profile/photo_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows the user; dark mode is saved in prefs', (tester) async {
    final deps = await pumpBookTrack(tester);
    await openTab(tester, 'Profile');

    expect(find.text('Emily Johnson'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(deps.prefs.getString('appearance'), 'dark');
  }, tags: 'exam');

  testWidgets('a blocked camera explains and opens the settings', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester);
    deps.photos.next = const PhotoBlocked();
    await openTab(tester, 'Profile');

    await tester.tap(find.byTooltip('Change photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(find.text('Camera is blocked'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(deps.photos.settingsOpened, 1);
  });

  testWidgets('a picked photo path is saved for the next start', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester);
    deps.photos.next = const PhotoPicked('/tmp/new.jpg');
    await openTab(tester, 'Profile');

    await tester.tap(find.byTooltip('Change photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Photo updated'), findsOneWidget);
    expect(deps.prefs.getString('profile_photo_path'), '/documents/kept.jpg');
  });

  testWidgets('About shows version, mode and hosts', (tester) async {
    await pumpBookTrack(tester);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('About BookTrack'));
    await tester.pumpAndSettle();

    expect(find.text('0.2.0 (2)'), findsOneWidget);
    expect(
      find.text('real APIs'),
      findsOneWidget,
      reason: 'no USE_FAKES in tests',
    );
    expect(find.text('openlibrary.org'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
  });

  testWidgets('profile fits the largest system font', (tester) async {
    await pumpBookTrack(tester, textScale: 2);
    await openTab(tester, 'Profile');

    expect(tester.takeException(), isNull);
  });
}
