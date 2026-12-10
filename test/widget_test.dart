import 'package:buku_siap_pinjam/app/routes.dart';
import 'package:buku_siap_pinjam/controllers/auth_controller.dart';
import 'package:buku_siap_pinjam/controllers/book_controller.dart';
import 'package:buku_siap_pinjam/models/book.dart';
import 'package:buku_siap_pinjam/models/user.dart';
import 'package:buku_siap_pinjam/pages/book_detail_page.dart';
import 'package:buku_siap_pinjam/pages/reader_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// BookController tanpa network call saat onInit.
class _TestBookController extends BookController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

/// AuthController tanpa cek sesi saat onInit.
class _TestAuthController extends AuthController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  late _TestBookController bookController;
  late _TestAuthController authController;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    bookController =
        Get.put<BookController>(_TestBookController()) as _TestBookController;
    authController =
        Get.put<AuthController>(_TestAuthController()) as _TestAuthController;
    bookController.allBooks.assignAll(bookController.generateDummyBooks());
    bookController.resetFilters();
  });

  tearDown(Get.reset);

  group('BookController filter', () {
    test('kategori selalu dari semua buku, diawali Semua', () {
      bookController.filterByCategory('Science');
      final categories = bookController.categories;
      expect(categories.first, 'Semua');
      expect(categories, containsAll(['Fiction', 'Science', 'History']));
    });

    test('filter kategori dan pencarian digabung', () {
      bookController.filterByCategory('Science');
      expect(bookController.filteredBooks, isNotEmpty);
      expect(
        bookController.filteredBooks.every((b) => b.category == 'Science'),
        isTrue,
      );

      final target = bookController.filteredBooks.first;
      bookController.searchBooks(target.title);
      expect(bookController.filteredBooks, contains(target));
      expect(
        bookController.filteredBooks.every((b) => b.category == 'Science'),
        isTrue,
      );

      bookController.searchBooks('zzz-tidak-ada');
      expect(bookController.filteredBooks, isEmpty);

      bookController.resetFilters();
      expect(
        bookController.filteredBooks.length,
        bookController.allBooks.length,
      );
    });

    test('filteredBooks bukan alias allBooks', () {
      bookController.filteredBooks.clear();
      expect(bookController.allBooks, isNotEmpty);
    });
  });

  test('Book toJson/fromJson round-trip', () {
    final book = bookController.allBooks.first;
    final copy = Book.fromJson(book.toJson());
    expect(copy.toJson(), book.toJson());
  });

  testWidgets('detail buku tampil dengan daftar bab dan bisa favorit', (
    tester,
  ) async {
    authController.currentUser.value = const User(
      id: 'u1',
      name: 'Tester',
      email: 'tester@example.com',
    );
    final book = bookController.allBooks.first;

    await tester.pumpWidget(GetMaterialApp(home: BookDetailPage(book: book)));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text(book.title), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(book.chapters.first.title),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(book.chapters.first.title), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Iconsax.heart));
    await tester.pump();
    expect(authController.isBookFavorite(book.id), isTrue);
  });

  testWidgets('tap bab membuka reader di bab yang dipilih', (tester) async {
    final book = bookController.allBooks.first;

    await tester.pumpWidget(
      GetMaterialApp(home: const SizedBox.shrink(), getPages: AppPages.routes),
    );
    // Buka reader via named route dengan argumen map (sama seperti ChapterItem).
    Get.toNamed(Routes.reader, arguments: {'book': book, 'chapterIndex': 2});
    await tester.pumpAndSettle();

    expect(find.byType(ReaderPage), findsOneWidget);
    expect(find.text('3 / ${book.chapters.length}'), findsOneWidget);
    expect(find.text('Buku tidak ditemukan'), findsNothing);
  });
}
