import 'package:material_ui/material_ui.dart';

import 'model.dart';
import 'view_model.dart';

const Color _primary = Color(0xFF315B85);
const Color _background = Color(0xFFF7F9FC);

class BooksPage extends StatefulWidget {
  const BooksPage({super.key, required this.model});

  final BookViewModel model;

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final input = TextEditingController(text: 'Flutter');

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void search() {
    FocusScope.of(context).unfocus();

    if (input.text.trim().isEmpty) return;

    widget.model.search(input.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: ListenableBuilder(
        listenable: widget.model,
        builder: (context, _) {
          final vm = widget.model;

          final loading = vm.state == BookState.loading;
          final success = vm.state == BookState.success;
          final empty = vm.state == BookState.empty;
          final error = vm.state == BookState.error;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Biblioteca de livros',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263445),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Encontre livros para aprender e evoluir.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: input,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => search(),
                      decoration: InputDecoration(
                        hintText: 'Digite o nome de um livro ou tema',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: _primary,
                        ),
                        suffixIcon: IconButton(
                          tooltip: 'Limpar pesquisa',
                          onPressed: () => input.clear(),
                          icon: const Icon(
                            Icons.close,
                            color: Colors.black45,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: Color(0xFFE1E7EF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: Color(0xFFE1E7EF),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(11),
                          borderSide: const BorderSide(
                            color: _primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: loading ? null : search,
                        icon: const Icon(Icons.search),
                        label: const Text(
                          'Pesquisar livros',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (loading)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: _primary,
                ),
              if (vm.cached && (success || empty))
                const _SourceStatus(
                  text: 'Resultados salvos no cache local',
                  offline: true,
                ),
              if (!vm.cached && (success || empty))
                const _SourceStatus(
                  text: 'Resultados da Open Library',
                  offline: false,
                ),
              Expanded(
                child: _buildContent(
                  loading: loading,
                  success: success,
                  empty: empty,
                  error: error,
                  books: vm.books,
                  onRetry: () => vm.search(vm.query),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent({
    required bool loading,
    required bool success,
    required bool empty,
    required bool error,
    required List<Book> books,
    required VoidCallback onRetry,
  }) {
    if (loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _primary),
            SizedBox(height: 16),
            Text(
              'Buscando livros...',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      );
    }

    if (error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: Colors.black38,
              ),
              const SizedBox(height: 16),
              const Text(
                'Não foi possível buscar os livros',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF263445),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Verifique sua conexão com a internet e tente novamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (empty) {
      return const _EmptyBooks();
    }

    if (success && books.isNotEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        itemCount: books.length,
        separatorBuilder: (_, __) => const SizedBox(height: 11),
        itemBuilder: (context, index) {
          return _BookCard(
            book: books[index],
            index: index + 1,
          );
        },
      );
    }

    return const _WelcomeBooks();
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.index,
  });

  final Book book;
  final int index;

  void showCover(BuildContext context) {
    if (book.coverUrl == null) return;

    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Image.network(
                'https://covers.openlibrary.org/b/id/${book.coverId}-L.jpg',
                height: 380,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const _NoCover(
                  height: 180,
                  width: 130,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authors = book.authors.isEmpty
        ? 'Autor não informado'
        : book.authors.take(2).join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE8ECF1),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => showCover(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.coverUrl == null
                  ? const _NoCover(height: 100, width: 72)
                  : Image.network(
                      book.coverUrl!,
                      height: 100,
                      width: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const _NoCover(height: 100, width: 72),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263445),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  authors,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  book.firstPublishYear == null
                      ? 'Ano não informado'
                      : 'Publicado em ${book.firstPublishYear}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black45,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Resultado $index',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black38,
                  ),
                ),
                if (book.coverUrl != null)
                  const Text(
                    'Toque na capa para ampliar',
                    style: TextStyle(
                      fontSize: 10,
                      color: _primary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoCover extends StatelessWidget {
  const _NoCover({
    required this.height,
    required this.width,
  });

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: const Color(0xFFEAF0F7),
      alignment: Alignment.center,
      child: const Icon(
        Icons.menu_book_rounded,
        color: _primary,
        size: 29,
      ),
    );
  }
}

class _SourceStatus extends StatelessWidget {
  const _SourceStatus({
    required this.text,
    required this.offline,
  });

  final String text;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(
            offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
            size: 16,
            color: offline ? Colors.orange.shade800 : Colors.green.shade700,
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBooks extends StatelessWidget {
  const _EmptyBooks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_outlined,
              size: 58,
              color: _primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhum livro encontrado',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF263445),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Experimente pesquisar outro título ou assunto.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBooks extends StatelessWidget {
  const _WelcomeBooks();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 82,
              width: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0F7),
                borderRadius: BorderRadius.circular(23),
              ),
              child: const Icon(
                Icons.auto_stories_outlined,
                color: _primary,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Explore novos conhecimentos',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color(0xFF263445),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesquise livros e descubra novos conteúdos para seus estudos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
