class Book {
  const Book({
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
  });

  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;

  String? get coverUrl {
    if (coverId == null) return null;

    return 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'authors': authors,
      'firstPublishYear': firstPublishYear,
      'coverId': coverId,
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] as String? ?? 'Título indisponível',
      authors: List<String>.from(json['authors'] ?? const []),
      firstPublishYear: json['firstPublishYear'] as int?,
      coverId: json['coverId'] as int?,
    );
  }
}
