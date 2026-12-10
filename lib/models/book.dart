import 'json_util.dart';

class Category {
  const Category({required this.name, required this.slug, this.booksCount});

  final String name;
  final String slug;
  final int? booksCount;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    name: '${json['name'] ?? ''}',
    slug: '${json['slug'] ?? ''}',
    booksCount: asInt(json['books_count']),
  );
}

class Book {
  const Book({
    required this.id,
    required this.slug,
    required this.title,
    this.subtitle,
    this.author = '',
    this.publisher,
    this.isbn,
    this.publishedYear,
    this.pages,
    this.description,
    this.excerpt,
    this.coverUrl = '',
    this.categories = const [],
    this.copiesTotal,
    this.copiesAvailable,
    this.isAvailable,
    this.rating,
    this.ratingCount = 0,
    this.hasDigital = false,
    this.isFavorite = false,
  });

  final int id;
  final String slug;
  final String title;
  final String? subtitle;

  /// Authors joined with ", ".
  final String author;
  final String? publisher;
  final String? isbn;
  final int? publishedYear;
  final int? pages;
  final String? description;
  final String? excerpt;
  final String coverUrl;
  final List<String> categories;
  final int? copiesTotal;
  final int? copiesAvailable;
  final bool? isAvailable;
  final double? rating;
  final int ratingCount;
  final bool hasDigital;
  final bool isFavorite;

  String get category => categories.isEmpty ? '' : categories.first;

  /// "2 dari 3 eksemplar tersedia", or null when stock is unknown.
  String? get stockLabel {
    if (copiesAvailable == null || copiesTotal == null) return null;
    if (copiesTotal == 0) return 'Belum ada eksemplar';
    return '$copiesAvailable dari $copiesTotal eksemplar tersedia';
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    String author = '';
    if (json['author'] is String) {
      author = json['author'] as String;
    } else if (json['authors'] is List) {
      author = (json['authors'] as List)
          .map((a) => a is Map ? '${a['name']}' : '$a')
          .join(', ');
    }

    final cats = <String>[];
    if (json['categories'] is List) {
      for (final c in json['categories'] as List) {
        cats.add(c is Map ? '${c['name']}' : '$c');
      }
    } else if (json['category'] is String) {
      cats.add(json['category'] as String);
    }

    final available = asInt(json['copies_available']);
    return Book(
      id: asInt(json['id']) ?? 0,
      slug: '${json['slug'] ?? ''}',
      title: '${json['title'] ?? ''}',
      subtitle: json['subtitle'] as String?,
      author: author,
      publisher: json['publisher'] as String?,
      isbn: json['isbn'] as String?,
      publishedYear: asInt(json['published_year']),
      pages: asInt(json['pages']),
      description: json['description'] as String?,
      excerpt: json['excerpt'] as String?,
      coverUrl: '${json['cover_url'] ?? ''}',
      categories: cats,
      copiesTotal: asInt(json['copies_total']),
      copiesAvailable: available,
      isAvailable: json['is_available'] is bool
          ? json['is_available'] as bool
          : (available == null ? null : available > 0),
      rating: asDouble(json['rating']),
      ratingCount: asInt(json['rating_count']) ?? 0,
      hasDigital: json['has_digital'] == true,
      isFavorite: json['is_favorite'] == true,
    );
  }

  Book copyWith({bool? isFavorite}) => Book(
    id: id,
    slug: slug,
    title: title,
    subtitle: subtitle,
    author: author,
    publisher: publisher,
    isbn: isbn,
    publishedYear: publishedYear,
    pages: pages,
    description: description,
    excerpt: excerpt,
    coverUrl: coverUrl,
    categories: categories,
    copiesTotal: copiesTotal,
    copiesAvailable: copiesAvailable,
    isAvailable: isAvailable,
    rating: rating,
    ratingCount: ratingCount,
    hasDigital: hasDigital,
    isFavorite: isFavorite ?? this.isFavorite,
  );
}
