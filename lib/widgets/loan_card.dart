import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import 'book_card.dart';
import 'app_ui.dart';
import 'ios_widgets.dart';

Color loanStatusColor(BuildContext context, LoanStatus status) =>
    switch (status) {
      LoanStatus.pending || LoanStatus.returnRequested => context.warningText,
      LoanStatus.approved => context.tint,
      LoanStatus.borrowed => context.successText,
      LoanStatus.overdue || LoanStatus.rejected => context.destructive,
      LoanStatus.returned || LoanStatus.cancelled => context.labelSecondary,
    };

/// One-line explanation under the status chip.
String loanDetailLine(Loan loan) => switch (loan.status) {
  LoanStatus.pending => 'Diajukan ${Helpers.formatDate(loan.requestedAt)}',
  LoanStatus.approved =>
    'Siap diambil di perpustakaan${loan.copyCode != null ? ' (kode ${loan.copyCode})' : ''}',
  LoanStatus.borrowed ||
  LoanStatus.overdue ||
  LoanStatus.returnRequested => 'Jatuh tempo ${Helpers.formatDate(loan.dueAt)}',
  LoanStatus.returned => 'Dikembalikan ${Helpers.formatDate(loan.returnedAt)}',
  LoanStatus.cancelled => 'Dibatalkan ${Helpers.formatDate(loan.cancelledAt)}',
  LoanStatus.rejected =>
    loan.rejectionReason == null || loan.rejectionReason!.isEmpty
        ? 'Permintaan ditolak'
        : 'Ditolak: ${loan.rejectionReason}',
};

/// Labels of the loan timeline. Kept distinct from the status labels so the
/// current state is only named once on the card.
const List<String> kLoanSteps = ['Diajukan', 'Disetujui', 'Diambil', 'Kembali'];

/// Index of the step a loan is on, [kLoanSteps].length when everything is
/// done, or null for loans that left the flow (rejected, cancelled).
int? loanStepIndex(LoanStatus status) => switch (status) {
  LoanStatus.pending => 0,
  LoanStatus.approved => 1,
  LoanStatus.borrowed || LoanStatus.overdue => 2,
  LoanStatus.returnRequested => 3,
  LoanStatus.returned => kLoanSteps.length,
  LoanStatus.rejected || LoanStatus.cancelled => null,
};

/// Four-step timeline: finished steps are filled green, the current one has a
/// ring, the rest are hairline.
class LoanTimeline extends StatelessWidget {
  const LoanTimeline({super.key, required this.status});

  final LoanStatus status;

  @override
  Widget build(BuildContext context) {
    final current = loanStepIndex(status);
    if (current == null) return const SizedBox.shrink();
    final accent = status == LoanStatus.overdue
        ? context.destructive
        : context.tint;
    final track = context.separator;

    Widget dot(int i) {
      if (i < current) {
        return DecoratedBox(
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          child: SizedBox(
            width: 18,
            height: 18,
            child: Icon(Icons.check_rounded, size: 13, color: context.onTint),
          ),
        );
      }
      if (i == current) {
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accent, width: 2),
            color: context.surface,
          ),
          child: SizedBox(
            width: 18,
            height: 18,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(width: 8, height: 8),
              ),
            ),
          ),
        );
      }
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: context.labelTertiary.withValues(alpha: 0.6),
          ),
        ),
        child: const SizedBox(width: 18, height: 18),
      );
    }

    Widget line(bool filled, {required bool visible}) => Expanded(
      child: visible
          ? Container(height: 2, color: filled ? accent : track)
          : const SizedBox.shrink(),
    );

    final stepCount = kLoanSteps.length;
    return Semantics(
      label: current >= stepCount
          ? 'Tahap peminjaman: selesai'
          : 'Tahap peminjaman: ${kLoanSteps[current]}, '
                'langkah ${current + 1} dari $stepCount',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < stepCount; i++)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 18,
                      child: Row(
                        children: [
                          line(i <= current, visible: i > 0),
                          dot(i),
                          line(i < current, visible: i < stepCount - 1),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      kLoanSteps[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == current
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: i == current
                            ? context.label
                            : context.labelSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

IconData loanStatusIcon(LoanStatus status) => switch (status) {
  LoanStatus.pending => CupertinoIcons.clock,
  LoanStatus.approved => CupertinoIcons.bag_fill,
  LoanStatus.borrowed => CupertinoIcons.book_fill,
  LoanStatus.overdue => CupertinoIcons.exclamationmark_triangle_fill,
  LoanStatus.returnRequested => CupertinoIcons.arrow_uturn_left,
  LoanStatus.returned => CupertinoIcons.checkmark_circle_fill,
  LoanStatus.cancelled => CupertinoIcons.xmark_circle,
  LoanStatus.rejected => CupertinoIcons.xmark_circle_fill,
};

class LoanCard extends StatelessWidget {
  const LoanCard({
    super.key,
    required this.loan,
    this.onCancel,
    this.onReturn,
    this.busy = false,
  });

  final Loan loan;
  final VoidCallback? onCancel;
  final VoidCallback? onReturn;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final book = loan.book;
    final color = loanStatusColor(context, loan.status);
    final hasTimeline = loanStepIndex(loan.status) != null;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.margin,
        vertical: 6,
      ),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PressableScale(
              semanticLabel: book?.title,
              onTap: book == null
                  ? null
                  : () => Get.toNamed(Routes.bookDetail, arguments: book),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCover(book: book, width: 72, height: 108),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book?.title ?? 'Buku',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title3(color: context.label),
                        ),
                        if (book != null && book.author.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.callout(
                              color: context.labelSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: StatusBadge(
                            label: loan.statusLabel,
                            color: color,
                            icon: loanStatusIcon(loan.status),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loanDetailLine(loan),
                          style:
                              AppText.caption(
                                color: loan.isLate
                                    ? context.destructive
                                    : context.labelSecondary,
                              ).copyWith(
                                fontWeight: loan.isLate
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontFeatures: kTabular,
                                height: 1.3,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (hasTimeline) ...[
              const SizedBox(height: 16),
              LoanTimeline(status: loan.status),
            ],
            if (loan.canCancel || loan.canRequestReturn) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (loan.canCancel)
                    Expanded(
                      child: AppButton(
                        label: 'Batalkan',
                        style: AppButtonStyle.danger,
                        compact: true,
                        loading: busy,
                        onPressed: onCancel,
                      ),
                    ),
                  if (loan.canCancel && loan.canRequestReturn)
                    const SizedBox(width: 10),
                  if (loan.canRequestReturn)
                    Expanded(
                      child: AppButton(
                        label: 'Kembalikan',
                        style: AppButtonStyle.secondary,
                        compact: true,
                        loading: busy,
                        onPressed: onReturn,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
