import 'package:flutter/foundation.dart';

import 'model.dart';
import 'repository.dart';

enum BookState {
  idle,
  loading,
  success,
  empty,
  error,
}

class BookViewModel extends ChangeNotifier {
  BookViewModel(this.repository);

  final Books repository;

  BookState state = BookState.idle;
  List<Book> books = [];
  bool cached = false;
  String query = '';

  bool _disposed = false;

  Future<void> search(String value) async {
    if (state == BookState.loading || value.trim().isEmpty) return;

    query = value.trim();
    state = BookState.loading;
    cached = false;
    books = [];

    notifyListeners();

    try {
      final result = await repository.search(query);

      books = result.books;
      cached = result.cached;

      state = books.isEmpty ? BookState.empty : BookState.success;
    } catch (_) {
      state = BookState.error;
    }

    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
