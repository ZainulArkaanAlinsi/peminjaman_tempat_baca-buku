import 'package:buku_siap_pinjam/models/app_notification.dart';
import 'package:buku_siap_pinjam/models/book.dart';
import 'package:buku_siap_pinjam/models/chapter.dart';
import 'package:buku_siap_pinjam/models/loan.dart';
import 'package:buku_siap_pinjam/models/paged.dart';
import 'package:buku_siap_pinjam/models/review.dart';
import 'package:buku_siap_pinjam/services/api_client.dart';
import 'package:buku_siap_pinjam/services/book_service.dart';
import 'package:buku_siap_pinjam/services/loan_service.dart';
import 'package:buku_siap_pinjam/services/notification_service.dart';
import 'package:buku_siap_pinjam/services/reading_service.dart';
import 'package:buku_siap_pinjam/services/token_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// ApiClient that never touches the network (fakes override the services).
ApiClient offlineClient() => ApiClient(
  httpClient: MockClient((_) async => http.Response('{}', 200)),
  tokenStore: MemoryTokenStore(),
  baseUrl: 'http://test.local/api/v1',
);

Book testBook({
  int id = 1,
  String slug = 'laskar-pelangi',
  String title = 'Laskar Pelangi',
  bool favorite = false,
  int available = 2,
  int total = 3,
  bool digital = true,
  List<String> categories = const ['Fiksi'],
}) => Book(
  id: id,
  slug: slug,
  title: title,
  author: 'Andrea Hirata',
  description: 'Kisah sepuluh anak Belitung.',
  coverUrl: '',
  categories: categories,
  copiesAvailable: available,
  copiesTotal: total,
  isAvailable: available > 0,
  rating: 4.5,
  ratingCount: 2,
  hasDigital: digital,
  isFavorite: favorite,
  pages: 300,
);

Loan testLoan({
  int id = 1,
  LoanStatus status = LoanStatus.pending,
  Book? book,
  bool canCancel = false,
  bool canReturn = false,
}) => Loan(
  id: id,
  status: status,
  statusLabel: status.label,
  book: book ?? testBook(),
  requestedAt: DateTime(2026, 12, 1),
  dueAt: DateTime(2026, 12, 15),
  canCancel: canCancel,
  canRequestReturn: canReturn,
);

class FakeBookService extends BookService {
  FakeBookService({this.books = const []}) : super(offlineClient());

  List<Book> books;
  final List<String> favoriteCalls = [];
  bool failFavorite = false;
  List<Review> reviewList = const [];

  @override
  Future<Paged<Book>> list({
    int page = 1,
    String? query,
    String? category,
    bool? available,
    String? sort,
    int perPage = 20,
  }) async {
    final result = books.where((b) {
      if (query != null &&
          query.isNotEmpty &&
          !b.title.toLowerCase().contains(query.toLowerCase())) {
        return false;
      }
      if (category != null &&
          category.isNotEmpty &&
          !b.categories.contains(category)) {
        return false;
      }
      return true;
    }).toList();
    return Paged(items: result);
  }

  @override
  Future<List<Book>> featured() async => books;

  @override
  Future<List<Book>> popular() async => books;

  @override
  Future<List<Category>> categories() async => const [
    Category(name: 'Fiksi', slug: 'Fiksi'),
  ];

  @override
  Future<Book> show(String slug) async =>
      books.firstWhere((b) => b.slug == slug);

  @override
  Future<Paged<Review>> reviews(String slug, {int page = 1}) async =>
      Paged(items: reviewList);

  @override
  Future<Paged<Book>> favorites({int page = 1}) async =>
      Paged(items: books.where((b) => b.isFavorite).toList());

  @override
  Future<void> addFavorite(int bookId) async {
    favoriteCalls.add('add:$bookId');
    if (failFavorite) {
      throw ApiException(status: 0, message: networkErrorMessage);
    }
  }

  @override
  Future<void> removeFavorite(String slug) async {
    favoriteCalls.add('remove:$slug');
    if (failFavorite) {
      throw ApiException(status: 0, message: networkErrorMessage);
    }
  }
}

class FakeLoanService extends LoanService {
  FakeLoanService({this.active = const [], this.history = const []})
    : super(offlineClient());

  List<Loan> active;
  List<Loan> history;
  final List<int> cancelled = [];

  @override
  Future<Paged<Loan>> list({String scope = 'active', int page = 1}) async =>
      Paged(items: scope == 'history' ? history : active);

  @override
  Future<Loan> cancel(int id) async {
    cancelled.add(id);
    final loan = active.firstWhere((l) => l.id == id);
    active = active.where((l) => l.id != id).toList();
    final done = testLoan(
      id: id,
      status: LoanStatus.cancelled,
      book: loan.book,
    );
    history = [done, ...history];
    return done;
  }
}

class FakeReadingService extends ReadingService {
  FakeReadingService({this.chapterCount = 3, this.startAt = 1})
    : super(offlineClient());

  final int chapterCount;
  final int startAt;
  final List<(int, int)> saved = [];

  @override
  Future<List<ChapterSummary>> chapters(String slug) async => [
    for (var i = 1; i <= chapterCount; i++)
      ChapterSummary(position: i, title: 'Bab $i'),
  ];

  @override
  Future<Chapter> chapter(String slug, int position) async => Chapter(
    position: position,
    title: 'Bab $position',
    body: '<p>Isi bab $position</p>',
    total: chapterCount,
  );

  @override
  Future<ReadingProgress> progress(String slug) async =>
      ReadingProgress(chapterPosition: startAt, percent: 0);

  @override
  Future<void> saveProgress(String slug, int position, int percent) async {
    saved.add((position, percent));
  }
}

class FakeNotificationService extends NotificationService {
  FakeNotificationService({this.items = const []}) : super(offlineClient());

  List<AppNotification> items;

  @override
  Future<Paged<AppNotification>> list({int page = 1}) async =>
      Paged(items: items, unread: items.where((n) => !n.read).length);

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead() async {}
}
