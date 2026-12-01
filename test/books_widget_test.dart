import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:estuda_mobile/books/model.dart';
import 'package:estuda_mobile/books/repository.dart';
import 'package:estuda_mobile/books/view_model.dart';
import 'package:estuda_mobile/books/page.dart';

class RecoveringBooks implements Books {
  int calls = 0;

  @override
  Future<BookResult> search(String query) async {
    if (calls++ == 0) {
      throw StateError('offline');
    }

    return const BookResult(
      [
        Book(
          title: 'Livro de teste',
          authors: ['Autor de teste'],
          firstPublishYear: 2024,
        ),
      ],
      cached: true,
    );
  }
}

void main() {
  testWidgets('erro, retry e indicação de cache', (tester) async {
    final vm = BookViewModel(RecoveringBooks());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BooksPage(model: vm),
        ),
      ),
    );

    await tester.tap(find.text('Pesquisar livros'));
    await tester.pumpAndSettle();

    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Livro de teste'), findsOneWidget);
    expect(find.text('Autor de teste'), findsOneWidget);
    expect(find.text('Publicado em 2024'), findsOneWidget);

    expect(
      find.textContaining('cache local'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
}
