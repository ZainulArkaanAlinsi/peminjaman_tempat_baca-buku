import 'package:buku_siap_pinjam/app/theme.dart';
import 'package:buku_siap_pinjam/controllers/auth_controller.dart';
import 'package:buku_siap_pinjam/controllers/book_controller.dart';
import 'package:buku_siap_pinjam/controllers/favorites_controller.dart';
import 'package:buku_siap_pinjam/controllers/loans_controller.dart';
import 'package:buku_siap_pinjam/controllers/notifications_controller.dart';
import 'package:buku_siap_pinjam/controllers/shell_controller.dart';
import 'package:buku_siap_pinjam/models/app_notification.dart';
import 'package:buku_siap_pinjam/models/loan.dart';
import 'package:buku_siap_pinjam/models/user.dart';
import 'package:buku_siap_pinjam/pages/account_page.dart';
import 'package:buku_siap_pinjam/pages/book_detail_page.dart';
import 'package:buku_siap_pinjam/pages/catalog_page.dart';
import 'package:buku_siap_pinjam/pages/favorites_page.dart';
import 'package:buku_siap_pinjam/pages/home_page.dart';
import 'package:buku_siap_pinjam/pages/loans_page.dart';
import 'package:buku_siap_pinjam/pages/login_page.dart';
import 'package:buku_siap_pinjam/pages/main_shell.dart';
import 'package:buku_siap_pinjam/pages/notifications_page.dart';
import 'package:buku_siap_pinjam/pages/reader_page.dart';
import 'package:buku_siap_pinjam/pages/register_page.dart';
import 'package:buku_siap_pinjam/services/auth_service.dart';
import 'package:buku_siap_pinjam/services/book_service.dart';
import 'package:buku_siap_pinjam/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

/// Pumps the redesigned screens at narrow and regular phone widths and at
/// larger text scales. Any RenderFlex overflow or build error fails the test.
void main() {
  late FakeBookService books;
  late FakeLoanService loans;

  setUp(() {
    Get.testMode = true;
    books = FakeBookService(
      books: [
        for (var i = 1; i <= 8; i++)
          testBook(
            id: i,
            slug: 'buku-$i',
            title: i.isEven
                ? 'Judul yang sangat panjang sekali untuk buku nomor $i'
                : 'Buku $i',
            favorite: i == 1,
            available: i % 3 == 0 ? 0 : 2,
          ),
      ],
    );
    loans = FakeLoanService(
      active: [
        testLoan(
          id: 1,
          status: LoanStatus.pending,
          canCancel: true,
          book: testBook(id: 1, slug: 'buku-1', title: 'Buku 1'),
        ),
        testLoan(
          id: 2,
          status: LoanStatus.borrowed,
          canReturn: true,
          book: testBook(
            id: 2,
            slug: 'buku-2',
            title: 'Judul yang sangat panjang sekali untuk buku nomor 2',
          ),
        ),
        testLoan(
          id: 3,
          status: LoanStatus.approved,
          book: testBook(id: 3, slug: 'buku-3', title: 'Buku 3'),
        ),
      ],
      history: [
        testLoan(
          id: 9,
          status: LoanStatus.returned,
          book: testBook(id: 4, slug: 'buku-4', title: 'Buku 4'),
        ),
      ],
    );
    final api = offlineClient();
    Get.put<BookService>(books);
    final auth = Get.put(AuthController(service: AuthService(api), api: api));
    auth.currentUser.value = const User(
      id: 1,
      name: 'Sari Pembaca Panjang Sekali',
      email: 'anggota@bukusiappinjam.test',
    );
    Get.put(ShellController());
    Get.put(BookController(service: books));
    Get.put(LoansController(service: loans));
    Get.put(FavoritesController(service: books));
    Get.put<NotificationService>(
      FakeNotificationService(
        items: [
          const AppNotification(
            id: '1',
            title: 'Permintaan pinjam disetujui dan siap diambil',
            body: 'Ambil bukumu di perpustakaan sebelum batas waktu.',
            bookSlug: 'buku-1',
          ),
          const AppNotification(
            id: '2',
            title: 'Pengingat',
            body: '',
            read: true,
          ),
        ],
      ),
    );
    Get.put(NotificationsController());
  });

  tearDown(Get.reset);

  const sizes = <Size>[Size(320, 690), Size(390, 844)];
  const scales = <double>[1.0, 1.3];

  Future<void> pumpAt(
    WidgetTester tester,
    Widget page,
    Size size,
    double scale,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: page,
      ),
    );
    // Settle loads and entrance animations without waiting on timers.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
  }

  final pages = <String, Widget Function()>{
    'home': () => Scaffold(body: HomePage()),
    'catalog': () => const Scaffold(body: CatalogPage()),
    'loans': () => Scaffold(body: LoansPage()),
    'account': () => Scaffold(body: AccountPage()),
    'favorites': () => const FavoritesPage(),
    'notifications': () => const NotificationsPage(),
    'login': () => LoginPage(),
    'register': () => RegisterPage(),
    'shell': () => const MainShell(),
  };

  for (final entry in pages.entries) {
    for (final size in sizes) {
      for (final scale in scales) {
        testWidgets(
          '${entry.key} has no overflow at ${size.width.toInt()}px, text x$scale',
          (tester) async {
            if (entry.key == 'home') {
              await Get.find<BookController>().loadHome();
              await Get.find<LoansController>().load('active');
            }
            if (entry.key == 'catalog') {
              await Get.find<BookController>().loadBooks();
            }
            if (entry.key == 'loans') {
              await Get.find<LoansController>().load('active');
            }
            await pumpAt(tester, entry.value(), size, scale);
            if (entry.key == 'catalog') {
              expect(find.text('8 buku'), findsOneWidget);
            }
            // Let toasts and timers finish.
            await tester.pump(const Duration(seconds: 4));
          },
        );
      }
    }
  }

  for (final size in sizes) {
    for (final scale in scales) {
      testWidgets(
        'detail has no overflow at ${size.width.toInt()}px, text x$scale',
        (tester) async {
          final book = books.books[1];
          await pumpAt(
            tester,
            BookDetailPage(slug: book.slug, initial: book),
            size,
            scale,
          );
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -900),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          await tester.pump(const Duration(seconds: 4));
        },
      );

      testWidgets(
        'reader has no overflow at ${size.width.toInt()}px, text x$scale',
        (tester) async {
          await pumpAt(
            tester,
            ReaderPage(book: books.books.first, service: FakeReadingService()),
            size,
            scale,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
