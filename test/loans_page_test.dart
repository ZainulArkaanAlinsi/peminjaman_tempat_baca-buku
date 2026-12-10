import 'package:buku_siap_pinjam/controllers/loans_controller.dart';
import 'package:buku_siap_pinjam/models/loan.dart';
import 'package:buku_siap_pinjam/pages/loans_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'fakes.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  Future<LoansController> pumpPage(
    WidgetTester tester,
    FakeLoanService service,
  ) async {
    final controller = Get.put(LoansController(service: service));
    await controller.load();
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(body: LoansPage(controller: controller)),
      ),
    );
    await tester.pump();
    return controller;
  }

  testWidgets('renders active loans with status, due date and actions', (
    tester,
  ) async {
    final service = FakeLoanService(
      active: [
        testLoan(
          id: 1,
          status: LoanStatus.pending,
          book: testBook(title: 'Bumi'),
          canCancel: true,
        ),
        testLoan(
          id: 2,
          status: LoanStatus.borrowed,
          book: testBook(id: 2, slug: 'bulan', title: 'Bulan'),
          canReturn: true,
        ),
      ],
    );
    await pumpPage(tester, service);

    expect(tester.takeException(), isNull);
    expect(find.text('Bumi'), findsOneWidget);
    expect(find.text('Menunggu persetujuan'), findsOneWidget);
    expect(find.text('Dipinjam'), findsOneWidget);
    expect(find.text('Jatuh tempo 15 Des 2026'), findsOneWidget);
    expect(find.text('Batalkan'), findsOneWidget);
    expect(find.text('Kembalikan'), findsOneWidget);
  });

  testWidgets('shows the empty state and switches to history', (tester) async {
    final service = FakeLoanService(
      history: [
        testLoan(
          id: 9,
          status: LoanStatus.returned,
          book: testBook(title: 'Lama'),
        ),
      ],
    );
    await pumpPage(tester, service);

    expect(find.text('Belum ada pinjaman aktif'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Lama'), findsOneWidget);
    expect(find.text('Dikembalikan'), findsWidgets);
    expect(find.text('Batalkan'), findsNothing);
  });

  testWidgets('cancel asks for confirmation and then calls the service', (
    tester,
  ) async {
    final service = FakeLoanService(
      active: [
        testLoan(
          id: 1,
          status: LoanStatus.pending,
          book: testBook(title: 'Bumi'),
          canCancel: true,
        ),
      ],
    );
    await pumpPage(tester, service);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(find.text('Batalkan peminjaman?'), findsOneWidget);
    expect(service.cancelled, isEmpty);

    await tester.tap(find.widgetWithText(CupertinoDialogAction, 'Batalkan'));
    await tester.pumpAndSettle();

    expect(service.cancelled, [1]);
    expect(find.text('Belum ada pinjaman aktif'), findsOneWidget);
    // Let the toast show, auto-dismiss and finish animating.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
