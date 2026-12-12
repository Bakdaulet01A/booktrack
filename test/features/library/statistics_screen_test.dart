import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('shows counts, pages and the joined subjects', (tester) async {
    await pumpBookTrack(tester);
    await openTab(tester, 'Statistics');

    expect(find.text('Books'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('246'), findsOneWidget, reason: '150 + 96 + 0 pages');
    expect(find.textContaining('Fantasy · 1'), findsOneWidget);
  });

  testWidgets('empty library offers Explore', (tester) async {
    await pumpBookTrack(
      tester,
      deps: TestDeps(entries: FakeEntryRepository(seed: const [])),
    );
    await openTab(tester, 'Statistics');

    expect(
      find.text('Add books to your library to see statistics.'),
      findsOneWidget,
    );
  });
}
