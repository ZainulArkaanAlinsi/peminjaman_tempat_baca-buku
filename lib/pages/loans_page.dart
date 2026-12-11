import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/loans_controller.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import '../widgets/app_ui.dart';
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
    final ok = await showAppConfirm(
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
    final ok = await showAppConfirm(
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

  static const _activeGroups = <(String, Set<LoanStatus>)>[
    ('Menunggu petugas', {LoanStatus.pending}),
    ('Siap diambil', {LoanStatus.approved}),
    ('Sedang dipinjam', {LoanStatus.borrowed, LoanStatus.overdue}),
    ('Pengembalian diajukan', {LoanStatus.returnRequested}),
  ];

  static const _historyGroups = <(String, Set<LoanStatus>)>[
    ('Selesai', {LoanStatus.returned}),
    ('Dibatalkan atau ditolak', {LoanStatus.cancelled, LoanStatus.rejected}),
  ];

  /// Loans grouped under section headers; loans with an unknown status go to
  /// a trailing group so nothing is ever hidden.
  List<Widget> _sections(
    BuildContext context,
    List<Loan> items,
    bool isActive,
  ) {
    final groups = isActive ? _activeGroups : _historyGroups;
    final used = <Loan>{};
    final out = <Widget>[];
    Widget card(Loan l) => Obx(
      () => LoanCard(
        loan: l,
        busy: _busyId.value == l.id,
        onCancel: () => _cancel(l),
        onReturn: () => _return(l),
      ),
    );
    for (final g in groups) {
      final list = items.where((l) => g.$2.contains(l.status)).toList();
      if (list.isEmpty) continue;
      used.addAll(list);
      out.add(_GroupHeader(title: g.$1, count: list.length));
      out.addAll(list.map(card));
    }
    final rest = items.where((l) => !used.contains(l)).toList();
    if (rest.isNotEmpty) {
      out.add(_GroupHeader(title: 'Lainnya', count: rest.length));
      out.addAll(rest.map(card));
    }
    return out;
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
          CupertinoSliverRefreshControl(onRefresh: controller.load),
          const SliverToBoxAdapter(
            child: ScreenHeader(
              title: 'Pinjaman',
              subtitle: 'Permintaan, pengambilan, pengembalian',
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.margin,
                4,
                AppSpace.margin,
                8,
              ),
              child: Obx(
                () => _Segmented(
                  value: controller.scope.value,
                  onChanged: controller.setScope,
                  options: const {
                    LoansController.scopeActive: 'Aktif',
                    LoansController.scopeHistory: 'Riwayat',
                  },
                ),
              ),
            ),
          ),
          Obx(() {
            final scope = controller.scope.value;
            final items = controller.listFor(scope).toList();
            if (controller.isLoading.value && items.isEmpty) {
              return const SliverToBoxAdapter(child: ListSkeleton());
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
            return SliverList.list(
              children: _sections(
                context,
                items,
                scope == LoansController.scopeActive,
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

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.margin,
        20,
        AppSpace.margin,
        6,
      ),
      child: Semantics(
        header: true,
        child: Text(
          '${title.toUpperCase()}  ·  $count',
          style: AppText.overline(
            color: context.labelSecondary,
          ).copyWith(fontFeatures: kTabular),
        ),
      ),
    );
  }
}

/// Two or more options in a sage track with a white thumb.
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.value,
    required this.onChanged,
    required this.options,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final Map<String, String> options;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.tintContainer,
        shape: squircle(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final e in options.entries)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == e.key,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(e.key),
                    child: AnimatedContainer(
                      duration: reduce
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      curve: const Cubic(0.2, 0.8, 0.2, 1),
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: value == e.key
                            ? context.surface
                            : Colors.transparent,
                        shape: squircle(AppRadius.sm + 1),
                        shadows: value == e.key ? context.cardShadow : null,
                      ),
                      child: Text(
                        e.value,
                        style: AppText.label(
                          color: value == e.key
                              ? context.label
                              : context.labelSecondary,
                        ).copyWith(fontSize: 15),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
