import 'dart:convert';
import 'package:http/http.dart' as http;
import 'model.dart';

class BookService {
  BookService(this.client);

  final http.Client client;

  Future<List<Book>> fetch(String query) async {
    final response = await client
        .get(
          Uri.https(
            'openlibrary.org',
            '/search.json',
            {
              'q': query,
              'limit': '15',
              'fields': 'title,author_name,first_publish_year,cover_i',
            },
          ),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = body['docs'] as List? ?? [];

    return docs.map((item) {
      final data = item as Map<String, dynamic>;

      return Book(
        title: data['title'] as String? ?? 'Título indisponível',
        authors: List<String>.from(
          data['author_name'] ?? const [],
        ),
        firstPublishYear: data['first_publish_year'] as int?,
        coverId: data['cover_i'] as int?,
      );
    }).toList();
  }
}
