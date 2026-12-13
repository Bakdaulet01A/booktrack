// R12: an answer that arrives after the screen (and its notifier) is gone
// must be dropped: no notifyListeners() on a disposed ChangeNotifier, no
// error. Each gate holds the repository answer until the model is disposed.
import 'dart:async';

import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/app/routes.dart';
import 'package:booktrack/features/auth/auth_user.dart';
import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:booktrack/features/catalogue/book.dart';
import 'package:booktrack/features/catalogue/book_details_model.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/catalogue/search_model.dart';
import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/library_model.dart';
import 'package:booktrack/features/library/stats_model.dart';
import 'package:booktrack/features/profile/profile_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import 'profile/fake_photo_source.dart';

class _GatedBooks extends FakeBookRepository {
  final gate = Completer<void>();

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    await gate.future;
    return super.search(query, page: page, limit: limit);
  }

  @override
  Future<Book> details(String workKey) async {
    await gate.future;
    return super.details(workKey);
  }
}

/// Holds the details answer only once [armed], so the app can start.
class _GatedDetails extends FakeBookRepository {
  final gate = Completer<void>();
  bool armed = false;

  @override
  Future<Book> details(String workKey) async {
    if (armed) await gate.future;
    return super.details(workKey);
  }
}

class _GatedEntries extends FakeEntryRepository {
  final gate = Completer<void>();

  @override
  Future<List<LibraryEntry>> fetchAll() async {
    await gate.future;
    return super.fetchAll();
  }
}

class _GatedAuth extends FakeAuthRepository {
  final gate = Completer<void>();

  @override
  Future<AuthUser> me() async {
    await gate.future;
    throw const NoConnectionException();
  }
}

Future<void> _expectSilentAfterDispose(
  ChangeNotifier model,
  Future<void> pending,
  Completer<void> gate,
) async {
  var after = 0;
  model.addListener(() => after++);
  model.dispose();
  gate.complete();
  // Would throw "used after being disposed" if the model notified.
  await expectLater(pending, completes);
  expect(after, 0);
}

void main() {
  const hobbit = Book(workKey: '/works/OL893415W', title: 'The Hobbit');

  test('BookDetailsModel: details after dispose are dropped', () async {
    final books = _GatedBooks();
    final model = BookDetailsModel(books, hobbit);
    final pending = model.load();
    await _expectSilentAfterDispose(model, pending, books.gate);
  });

  test('SearchModel: a search answer after dispose is dropped', () async {
    final books = _GatedBooks();
    final model = SearchModel(books, debounce: Duration.zero);
    final pending = model.search('hobbit');
    await _expectSilentAfterDispose(model, pending, books.gate);
  });

  test('SearchModel: a debounced query is not sent after dispose', () async {
    final books = FakeBookRepository();
    final model = SearchModel(books, debounce: const Duration(milliseconds: 5))
      ..onQueryChanged('hobbit');
    model.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(books.searchCalls, 0);
  });

  test('LibraryModel: a list after dispose is dropped', () async {
    final entries = _GatedEntries();
    final model = LibraryModel(entries);
    final pending = model.load();
    await _expectSilentAfterDispose(model, pending, entries.gate);
  });

  test('StatsModel: statistics after dispose are dropped', () async {
    final entries = _GatedEntries();
    final model = StatsModel(entries, FakeBookRepository());
    final pending = model.load();
    await _expectSilentAfterDispose(model, pending, entries.gate);
  });

  test('ProfileModel: an error after dispose is dropped', () async {
    SharedPreferences.setMockInitialValues({});
    final auth = _GatedAuth();
    final model = ProfileModel(
      auth,
      FakePhotoSource(),
      FakePhotoStore(),
      await SharedPreferences.getInstance(),
    );
    final pending = model.load();
    await _expectSilentAfterDispose(model, pending, auth.gate);
  });

  testWidgets('leaving Book Details while it loads: no error later', (
    tester,
  ) async {
    final books = _GatedDetails();
    final deps = TestDeps(books: books);
    await pumpBookTrack(tester, deps: deps);
    books.armed = true;
    // Open details directly; the screen's model waits on the gate.
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(navigator.pushNamed(Routes.bookDetails, arguments: hobbit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BackButton), findsOneWidget); // details are open

    navigator.pop();
    // Let the route finish closing, so its BookDetailsModel is disposed.
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    books.gate.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
