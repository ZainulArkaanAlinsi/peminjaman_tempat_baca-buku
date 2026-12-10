import 'package:buku_siap_pinjam/controllers/book_controller.dart';
import 'package:buku_siap_pinjam/pages/catalog_page.dart';
import 'package:buku_siap_pinjam/widgets/book_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = Get.put(
      BookController(
        service: FakeBookService(
          books: [
            for (var i = 1; i <= 6; i++)
              testBook(
                id: i,
                slug: 'buku-$i',
                title: i.isEven ? 'Judul panjang sekali nomor $i' : 'Buku $i',
              ),
          ],
        ),
      ),
    );
    await controller.loadBooks();
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: CatalogPage())),
    );
    await tester.pump();
  }

  testWidgets('catalog shows a 2 column grid on phones', (tester) async {
    await pump(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);
    final cards = find.byType(BookCard);
    expect(cards, findsWidgets);
    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));
    final third = tester.getTopLeft(cards.at(2));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(third.dy, greaterThan(first.dy));
    expect(tester.getSize(cards.at(0)), tester.getSize(cards.at(1)));
  });

  testWidgets('catalog uses more columns on wide screens', (tester) async {
    await pump(tester, const Size(900, 900));
    expect(tester.takeException(), isNull);
    final cards = find.byType(BookCard);
    final firstRowY = tester.getTopLeft(cards.at(0)).dy;
    var inRow = 0;
    for (var i = 0; i < 6; i++) {
      if (tester.getTopLeft(cards.at(i)).dy == firstRowY) inRow++;
    }
    expect(inRow, greaterThanOrEqualTo(3));
  });
}
