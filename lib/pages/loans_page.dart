import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/loans_controller.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/loan_card.dart';
import '../widgets/state_views.dart';

/// Pinjaman tab: active loans and history.
class LoansPage extends StatelessWidget {
  LoansPage({super.key, LoansController? controller})
    : controller = controller ?? Get.find<LoansController>();

  final LoansController controller;
  final RxnInt _busyId = RxnInt();

  Future<void> _cancel(Loan loan) async {
    final ok = await showIosConfirm(
      title: 'Batalkan peminjaman?',
      message:
          'Permintaan untuk "${loan.book?.title ?? 'buku ini'}" '
          'akan dibatalkan.',
      confirmLabel: 'Batalkan',
      cancelLabel: 'Kembali',
      destructive: true,
    );
    if (!ok) return;
    await _run(loan, () => controller.cancel(loan), 'Peminjaman dibatalkan.');
  }

  Future<void> _return(Loan loan) async {
    final ok = await showIosConfirm(
      title: 'Kembalikan buku?',
      message:
          'Petugas akan diberi tahu. Serahkan "${loan.book?.title ?? 'buku'}" '
          'ke perpustakaan untuk menyelesaikan pengembalian.',
      confirmLabel: 'Ajukan pengembalian',
      cancelLabel: 'Kembali',
    );
    if (!ok) return;
    await _run(
      loan,
      () => controller.requestReturn(loan),
      'Pengembalian diajukan.',
    );
  }

  Future<void> _run(
    Loan loan,
    Future<void> Function() action,
    String done,
  ) async {
    _busyId.value = loan.id;
    try {
      await action();
      AppToast.show(done);
    } catch (e) {
      AppToast.show(Helpers.errorText(e), isError: true);
    } finally {
      _busyId.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) controller.loadMore();
        return false;
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          largeNavBar(context, 'Pinjaman'),
          CupertinoSliverRefreshControl(onRefresh: controller.load),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Obx(
                () => CupertinoSlidingSegmentedControl<String>(
                  backgroundColor: context.sunken,
                  thumbColor: context.surface,
                  groupValue: controller.scope.value,
                  onValueChanged: (v) {
                    if (v != null) controller.setScope(v);
                  },
                  children: const {
                    LoansController.scopeActive: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text('Aktif'),
                    ),
                    LoansController.scopeHistory: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Text('Riwayat'),
                    ),
                  },
                ),
              ),
            ),
          ),
          Obx(() {
            final scope = controller.scope.value;
            final items = controller.listFor(scope).toList();
            if (controller.isLoading.value && items.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CupertinoActivityIndicator(radius: 14)),
              );
            }
            if (items.isEmpty && controller.error.value.isNotEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorState(
                  message: controller.error.value,
                  onRetry: controller.load,
                ),
              );
            }
            if (items.isEmpty) {
              final isActive = scope == LoansController.scopeActive;
              return SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: CupertinoIcons.book,
                  title: isActive
                      ? 'Belum ada pinjaman aktif'
                      : 'Belum ada riwayat',
                  message: isActive
                      ? 'Cari buku di Katalog lalu ajukan peminjaman.'
                      : 'Pinjaman yang selesai akan muncul di sini.',
                ),
              );
            }
            return SliverList.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => Obx(
                () => LoanCard(
                  loan: items[i],
                  busy: _busyId.value == items[i].id,
                  onCancel: () => _cancel(items[i]),
                  onReturn: () => _return(items[i]),
                ),
              ),
            );
          }),
          SliverToBoxAdapter(
            child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
          ),
        ],
      ),
    );
  }
}
