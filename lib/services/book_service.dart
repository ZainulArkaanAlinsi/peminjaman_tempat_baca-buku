import '../models/book.dart';
import '../models/json_util.dart';
import '../models/paged.dart';
import '../models/review.dart';
import 'api_client.dart';

/// Catalogue, favorites and reviews.
class BookService {
  BookService(this.api);

  final ApiClient api;

  Future<Paged<Book>> list({
    int page = 1,
    String? query,
    String? category,
    bool? available,
    String? sort,
    int perPage = 20,
  }) async => Paged.fromJson(
    await api.get(
      '/books',
      query: {
        'page': page,
        'per_page': perPage,
        'q': query?.trim(),
        'category': category,
        if (available == true) 'available': 1,
        'sort': sort,
      },
    ),
    Book.fromJson,
  );

  Future<List<Book>> featured() async =>
      listOf(await api.get('/books/featured')).map(Book.fromJson).toList();

  Future<List<Book>> popular() async =>
      listOf(await api.get('/books/popular')).map(Book.fromJson).toList();

  Future<List<Category>> categories() async =>
      listOf(await api.get('/categories')).map(Category.fromJson).toList();

  Future<Book> show(String slug) async =>
      Book.fromJson(unwrap(await api.get('/books/$slug')));

  Future<Paged<Book>> favorites({int page = 1}) async => Paged.fromJson(
    await api.get('/favorites', query: {'page': page}),
    Book.fromJson,
  );

  Future<void> addFavorite(int bookId) =>
      api.post('/favorites', body: {'book_id': bookId});

  Future<void> removeFavorite(String slug) => api.delete('/favorites/$slug');

  Future<Paged<Review>> reviews(String slug, {int page = 1}) async =>
      Paged.fromJson(
        await api.get('/books/$slug/reviews', query: {'page': page}),
        Review.fromJson,
      );

  Future<Review> createReview(String slug, int rating, String? body) async =>
      Review.fromJson(
        unwrap(
          await api.post(
            '/books/$slug/reviews',
            body: {'rating': rating, 'body': body},
          ),
        ),
      );

  Future<Review> updateReview(int id, int rating, String? body) async =>
      Review.fromJson(
        unwrap(
          await api.put('/reviews/$id', body: {'rating': rating, 'body': body}),
        ),
      );
}
