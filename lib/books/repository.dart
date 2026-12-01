import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'model.dart';
import 'service.dart';

class BookResult {
  const BookResult(this.books, {required this.cached});

  final List<Book> books;
  final bool cached;
}

abstract class Books {
  Future<BookResult> search(String query);
}

class BookRepository implements Books {
  BookRepository(this.service, this.preferences);

  final BookService service;
  final SharedPreferences preferences;

  @override
  Future<BookResult> search(String query) async {
    final key = 'books.v2.${query.trim().toLowerCase()}';

    try {
      final books = await service.fetch(query);

      await preferences.setString(
        key,
        jsonEncode({
          'time': DateTime.now().millisecondsSinceEpoch,
          'books': books.map((book) => book.toJson()).toList(),
        }),
      );

      return BookResult(books, cached: false);
    } catch (_) {
      final raw = preferences.getString(key);

      if (raw == null) rethrow;

      final cache = jsonDecode(raw) as Map<String, dynamic>;

      final saved = DateTime.fromMillisecondsSinceEpoch(
        cache['time'] as int,
      );

      if (DateTime.now().difference(saved) > const Duration(days: 7)) {
        rethrow;
      }

      final books = (cache['books'] as List)
          .map(
            (item) => Book.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();

      return BookResult(books, cached: true);
    }
  }
}
