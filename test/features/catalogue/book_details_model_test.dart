import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/catalogue/book.dart';
import 'package:booktrack/features/catalogue/book_details_model.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('merge keeps the search authors and adds the work fields', () {
    const search = Book(
      workKey: '/works/OL45804W',
      title: 'Fantastic Mr Fox',
      authors: ['Roald Dahl'],
      firstPublishYear: 1970,
    );
    const work = Book(
      workKey: '/works/OL45804W',
      title: 'Fantastic Mr Fox',
      coverId: 6498519,
      description: 'A fox.',
      subjects: ['Foxes'],
    );

    final merged = BookDetailsModel.merge(search, work);

    expect(merged.authors, ['Roald Dahl']);
    expect(merged.firstPublishYear, 1970);
    expect(merged.description, 'A fox.');
    expect(merged.coverId, 6498519);
    expect(merged.subjects, ['Foxes']);
  });

  test('load shows the search result first, then the details', () async {
    final initial = FakeBookRepository.books.first.copyWith();
    final model = BookDetailsModel(FakeBookRepository(), initial);

    expect(model.isLoading, isTrue);
    expect(model.book.title, 'The Hobbit');
    await model.load();

    expect(model.isLoading, isFalse);
    expect(model.book.description, isNotNull);
  });

  test('a book gone from the catalogue is NotFoundException', () async {
    final model = BookDetailsModel(
      FakeBookRepository(),
      const Book(workKey: '/works/GONE', title: 'Gone'),
    );

    await model.load();

    expect(model.error, isA<NotFoundException>());
  });
}
