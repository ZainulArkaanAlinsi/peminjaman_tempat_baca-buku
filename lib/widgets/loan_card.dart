import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import 'book_card.dart';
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.surface,
          shape: squircle(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                    BookCover(
                      url: book?.coverUrl ?? '',
                      width: 56,
                      height: 80,
                      radius: 8,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book?.title ?? 'Buku',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: context.label,
                            ),
                          ),
                          if (book != null && book.author.isNotEmpty)
                            Text(
                              book.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: context.labelSecondary,
                              ),
                            ),
                          const SizedBox(height: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                loan.statusLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            loanDetailLine(loan),
                            style: TextStyle(
                              fontSize: 13,
                              color: loan.isLate
                                  ? context.destructive
                                  : context.labelSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (loan.canCancel || loan.canRequestReturn) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (loan.canCancel)
                      Expanded(
                        child: _ActionButton(
                          label: 'Batalkan',
                          destructive: true,
                          busy: busy,
                          onPressed: onCancel,
                        ),
                      ),
                    if (loan.canCancel && loan.canRequestReturn)
                      const SizedBox(width: 10),
                    if (loan.canRequestReturn)
                      Expanded(
                        child: _ActionButton(
                          label: 'Kembalikan',
                          busy: busy,
                          onPressed: onReturn,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool destructive;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.destructive : context.tint;
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      minimumSize: const Size(44, 44),
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      onPressed: busy ? null : onPressed,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
