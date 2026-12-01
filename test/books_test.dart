import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:estuda_mobile/books/model.dart';
import 'package:estuda_mobile/books/repository.dart';
import 'package:estuda_mobile/books/view_model.dart';

class FakeBooks implements Books {
  final result = Completer<BookResult>();

  @override
  Future<BookResult> search(String query) => result.future;
}

void main() {
  test('loading e sucesso com cache', () async {
    final fake = FakeBooks();
    final vm = BookViewModel(fake);

    final future = vm.search('Flutter');

    expect(vm.state, BookState.loading);

    fake.result.complete(
      const BookResult(
        [Book(title: 'Livro')],
        cached: true,
      ),
    );

    await future;

    expect(vm.state, BookState.success);
    expect(vm.cached, true);
    expect(vm.books.first.title, 'Livro');

    vm.dispose();
  });

  test('vazio', () async {
    final fake = FakeBooks();
    final vm = BookViewModel(fake);

    final future = vm.search('x');

    fake.result.complete(
      const BookResult([], cached: false),
    );

    await future;

    expect(vm.state, BookState.empty);

    vm.dispose();
  });

  test('erro', () async {
    final fake = FakeBooks();
    final vm = BookViewModel(fake);

    final future = vm.search('x');

    fake.result.completeError(StateError('offline'));

    await future;

    expect(vm.state, BookState.error);

    vm.dispose();
  });

  test('modelo monta endereço da capa', () {
    const book = Book(
      title: 'Flutter',
      coverId: 12345,
    );

    expect(
      book.coverUrl,
      'https://covers.openlibrary.org/b/id/12345-M.jpg',
    );
  });

  test('modelo aceita livro sem capa', () {
    const book = Book(title: 'Livro sem capa');

    expect(book.coverUrl, isNull);
  });

  test('modelo converte dados do cache', () {
    final book = Book.fromJson({
      'title': 'Flutter',
      'authors': ['Autor de teste'],
      'firstPublishYear': 2024,
      'coverId': 123,
    });

    expect(book.title, 'Flutter');
    expect(book.authors.first, 'Autor de teste');
    expect(book.firstPublishYear, 2024);
    expect(book.coverId, 123);
  });
}
