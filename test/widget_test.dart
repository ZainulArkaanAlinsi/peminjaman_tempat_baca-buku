import 'package:buku_siap_pinjam/controllers/auth_controller.dart';
import 'package:buku_siap_pinjam/controllers/book_controller.dart';
import 'package:buku_siap_pinjam/controllers/favorites_controller.dart';
import 'package:buku_siap_pinjam/controllers/loans_controller.dart';
import 'package:buku_siap_pinjam/models/loan.dart';
import 'package:buku_siap_pinjam/pages/book_detail_page.dart';
import 'package:buku_siap_pinjam/pages/reader_page.dart';
import 'package:buku_siap_pinjam/services/api_client.dart';
import 'package:buku_siap_pinjam/services/auth_service.dart';
import 'package:buku_siap_pinjam/services/book_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

void main() {
  late FakeBookService books;
  late FakeLoanService loans;

  setUp(() {
    Get.testMode = true;
    books = FakeBookService(
      books: [
        testBook(),
        testBook(id: 2, slug: 'bumi', title: 'Bumi', categories: ['Fantasi']),
        testBook(id: 3, slug: 'sains', title: 'Kosmos', categories: ['Sains']),
      ],
    );
    loans = FakeLoanService();
    final ApiClient api = offlineClient();
    Get.put<BookService>(books);
    Get.put(AuthController(service: AuthService(api), api: api));
    Get.put(LoansController(service: loans));
    Get.put(FavoritesController(service: books));
  });

  tearDown(Get.reset);

  group('BookController', () {
    test('search and category filters are passed to the service', () async {
      final controller = BookController(service: books);
      await controller.loadBooks();
      expect(controller.books, hasLength(3));

      controller.category.value = 'Fantasi';
      await controller.loadBooks();
      expect(controller.books.map((b) => b.title), ['Bumi']);

      controller.category.value = '';
      controller.query.value = 'kosmos';
      await controller.loadBooks();
      expect(controller.books.map((b) => b.title), ['Kosmos']);
      expect(controller.isFiltered, isTrue);
    });

    test('loadHome fills featured, popular and categories', () async {
      final controller = BookController(service: books);
      await controller.loadHome();
      expect(controller.featured, hasLength(3));
      expect(controller.popular, hasLength(3));
      expect(controller.categories.single.name, 'Fiksi');
      expect(controller.homeError.value, isEmpty);
    });
  });

  testWidgets('detail shows real stock and favorite toggles optimistically', (
    tester,
  ) async {
    final book = books.books.first;
    await tester.pumpWidget(
      GetMaterialApp(
        home: BookDetailPage(slug: book.slug, initial: book),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Laskar Pelangi'), findsOneWidget);
    expect(find.text('2 dari 3 eksemplar tersedia'), findsOneWidget);
    expect(find.text('Pinjam buku'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Baca online'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Baca online'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byIcon(CupertinoIcons.heart),
      -200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.byIcon(CupertinoIcons.heart));
    await tester.pump();
    expect(find.byIcon(CupertinoIcons.heart_fill), findsOneWidget);
    expect(books.favoriteCalls, ['add:1']);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('favorite is reverted when the API call fails', (tester) async {
    books.failFavorite = true;
    final book = books.books.first;
    await tester.pumpWidget(
      GetMaterialApp(
        home: BookDetailPage(slug: book.slug, initial: book),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byIcon(CupertinoIcons.heart));
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(CupertinoIcons.heart), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.heart_fill), findsNothing);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets(
    'detail shows the existing loan status instead of the borrow button',
    (tester) async {
      loans.active = [
        testLoan(status: LoanStatus.approved, book: books.books.first),
      ];
      final book = books.books.first;
      await tester.pumpWidget(
        GetMaterialApp(
          home: BookDetailPage(slug: book.slug, initial: book),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Siap diambil'), findsOneWidget);
      expect(find.text('Pinjam buku'), findsNothing);
    },
  );

  testWidgets('reader resumes at the saved chapter and saves progress', (
    tester,
  ) async {
    final reading = FakeReadingService(chapterCount: 3, startAt: 2);
    await tester.pumpWidget(
      GetMaterialApp(
        home: ReaderPage(book: books.books.first, service: reading),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('BAB 2'), findsOneWidget);

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();

    expect(find.text('3 / 3'), findsOneWidget);
    expect(reading.saved, [(3, 100)]);
  });
}
