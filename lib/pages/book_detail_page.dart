import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/book_detail_controller.dart';
import '../controllers/shell_controller.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/review.dart';
import '../utils/helpers.dart';
import '../widgets/book_card.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/loan_card.dart';
import '../widgets/state_views.dart';

class BookDetailPage extends StatefulWidget {
  const BookDetailPage({super.key, required this.slug, this.initial});

  final String slug;
  final Book? initial;

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  late final BookDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      BookDetailController(widget.slug, initial: widget.initial),
      tag: widget.slug,
    );
  }

  @override
  void dispose() {
    Get.delete<BookDetailController>(tag: widget.slug);
    super.dispose();
  }

  Future<void> _borrow() async {
    final book = controller.book.value;
    if (book == null) return;
    final ok = await showIosConfirm(
      title: 'Pinjam "${book.title}"?',
      message: BookDetailController.rulesText,
      confirmLabel: 'Ajukan pinjam',
    );
    if (ok) await controller.borrow();
  }

  void _read(Book book) => Get.toNamed(Routes.reader, arguments: book);

  Future<void> _writeReview() async {
    final existing = controller.myReview;
    final result = await showModalBottomSheet<(int, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ReviewSheet(
        initialRating: existing?.rating ?? 0,
        initialBody: existing?.body ?? '',
      ),
    );
    if (result != null) await controller.saveReview(result.$1, result.$2);
  }

  String? _text(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final book = controller.book.value;
      if (book == null) {
        return Scaffold(
          appBar: AppBar(),
          body: controller.error.value.isNotEmpty
              ? ErrorState(
                  message: controller.error.value,
                  onRetry: controller.load,
                )
              : const Center(child: CupertinoActivityIndicator(radius: 14)),
        );
      }
      final loan = controller.activeLoan;
      return Scaffold(
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: context.groupedBg,
              actions: [
                IconButton(
                  tooltip: book.isFavorite
                      ? 'Hapus dari favorit'
                      : 'Simpan ke favorit',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: Icon(
                    book.isFavorite
                        ? CupertinoIcons.heart_fill
                        : CupertinoIcons.heart,
                    color: book.isFavorite ? context.destructive : context.tint,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    controller.toggleFavorite();
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
            CupertinoSliverRefreshControl(onRefresh: controller.load),
            SliverToBoxAdapter(child: _Hero(book: book)),
            SliverToBoxAdapter(child: _StatsGrid(book: book)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: InsetGroup(
                  header: 'Tentang buku',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _text(book.description) ??
                            _text(book.excerpt) ??
                            'Belum ada deskripsi untuk buku ini.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: context.label,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: _info(context, book)),
            if (book.hasDigital)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: InsetGroup(
                    dividerIndent: 60,
                    children: [
                      GroupRow(
                        title: 'Baca online',
                        subtitle: 'Buku ini punya versi digital.',
                        leading: SquircleIcon(
                          icon: CupertinoIcons.book_fill,
                          color: context.tint,
                        ),
                        onTap: () => _read(book),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _reviews(context, book)),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
        bottomNavigationBar: _BorrowBar(
          book: book,
          loan: loan,
          busy: controller.isBorrowing.value,
          onBorrow: _borrow,
          onViewLoan: () {
            Get.until((r) => r.settings.name == Routes.home || r.isFirst);
            Get.find<ShellController>().goTo(ShellController.loans);
          },
        ),
      );
    });
  }

  Widget _info(BuildContext context, Book book) {
    final rows = <(String, String)>[
      if (_text(book.publisher) != null) ('Penerbit', book.publisher!),
      if (book.publishedYear != null) ('Tahun terbit', '${book.publishedYear}'),
      if (_text(book.isbn) != null) ('ISBN', book.isbn!),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: InsetGroup(
        header: 'Informasi',
        children: [
          for (final r in rows)
            GroupRow(
              title: r.$1,
              showChevron: false,
              trailing: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.5,
                ),
                child: Text(
                  r.$2,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 17, color: context.labelSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _reviews(BuildContext context, Book book) {
    final list = controller.reviews.toList();
    final mine = controller.myReview;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: InsetGroup(
        header: book.ratingCount > 0
            ? 'Ulasan · ${book.ratingCount}'
            : 'Ulasan',
        dividerIndent: 60,
        children: [
          GroupRow(
            title: mine == null ? 'Tulis ulasan' : 'Ubah ulasanmu',
            leading: const SquircleIcon(
              icon: CupertinoIcons.star_fill,
              color: AppColors.amber,
            ),
            onTap: _writeReview,
          ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Belum ada ulasan.',
                style: TextStyle(fontSize: 15, color: context.labelSecondary),
              ),
            ),
          for (final r in list) _ReviewTile(review: r),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.isMine ? 'Kamu' : (review.author ?? 'Anggota'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.label,
                  ),
                ),
              ),
              _Stars(rating: review.rating),
            ],
          ),
          if (review.body != null && review.body!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.body!,
              style: TextStyle(fontSize: 15, height: 1.4, color: context.label),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            Helpers.timeAgo(review.createdAt),
            style: TextStyle(fontSize: 13, color: context.labelSecondary),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rating $rating dari 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              i <= rating ? CupertinoIcons.star_fill : CupertinoIcons.star,
              size: 14,
              color: AppColors.amber,
            ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.initialRating, required this.initialBody});

  final int initialRating;
  final String initialBody;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late int rating = widget.initialRating;
  late final TextEditingController body = TextEditingController(
    text: widget.initialBody,
  );

  @override
  void dispose() {
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ulasanmu', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    onPressed: () => setState(() => rating = i),
                    child: Icon(
                      i <= rating
                          ? CupertinoIcons.star_fill
                          : CupertinoIcons.star,
                      size: 30,
                      color: AppColors.amber,
                      semanticLabel: '$i bintang',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: body,
              placeholder: 'Ceritakan pendapatmu (opsional)',
              minLines: 3,
              maxLines: 5,
              maxLength: 2000,
              padding: const EdgeInsets.all(12),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: rating == 0
                    ? null
                    : () => Navigator.of(context).pop((rating, body.text)),
                child: const Text('Kirim'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final bg = context.groupedBg;
    final rating = book.rating;
    return ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        child: Column(
          children: [
            BookCover(book: book, width: 160, height: 240, radius: 8),
            const SizedBox(height: 22),
            if (book.category.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  book.category.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: context.tint,
                  ),
                ),
              ),
            Semantics(
              header: true,
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            if (_has(book.subtitle)) ...[
              const SizedBox(height: 4),
              Text(
                book.subtitle!.trim(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: context.labelSecondary),
              ),
            ],
            if (book.author.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                book.author,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: context.labelSecondary,
                ),
              ),
            ],
            if (rating != null) ...[
              const SizedBox(height: 10),
              Semantics(
                label: 'Rating ${rating.toStringAsFixed(1)} dari 5',
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        CupertinoIcons.star_fill,
                        size: 15,
                        color: AppColors.amber,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: context.label,
                          fontFeatures: kTabular,
                        ),
                      ),
                      if (book.ratingCount > 0)
                        Text(
                          '  ·  ${book.ratingCount} ulasan',
                          style: TextStyle(
                            fontSize: 14,
                            color: context.labelSecondary,
                            fontFeatures: kTabular,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (book.stockLabel != null) ...[
              const SizedBox(height: 14),
              _StockLine(book: book),
            ],
          ],
        ),
      ),
    );
  }

  static bool _has(String? s) => s != null && s.trim().isNotEmpty;
}

/// Stock sentence with a status dot, e.g. "2 dari 3 eksemplar tersedia".
class _StockLine extends StatelessWidget {
  const _StockLine({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final ok = book.isAvailable == true;
    final color = ok ? context.successText : context.labelSecondary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            book.stockLabel!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// 2x2 metadata grid: rating, pages, stock, category.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Rating', book.rating == null ? '-' : book.rating!.toStringAsFixed(1)),
      ('Halaman', book.pages == null ? '-' : '${book.pages}'),
      (
        'Stok',
        book.copiesAvailable == null
            ? '-'
            : '${book.copiesAvailable}/${book.copiesTotal ?? '-'}',
      ),
      ('Kategori', book.category.isEmpty ? '-' : book.category),
    ];

    Widget tile((String, String) item) => Expanded(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.surface,
          shape: squircle(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.$1.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: context.labelSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sansStyle(
                  20,
                  color: context.label,
                ).copyWith(fontFeatures: kTabular),
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              tile(items[0]),
              const SizedBox(width: 10),
              tile(items[1]),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              tile(items[2]),
              const SizedBox(width: 10),
              tile(items[3]),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar: borrow button, or the status of the loan the member
/// already has. Sits above the safe area.
class _BorrowBar extends StatelessWidget {
  const _BorrowBar({
    required this.book,
    required this.loan,
    required this.busy,
    required this.onBorrow,
    required this.onViewLoan,
  });

  final Book book;
  final Loan? loan;
  final bool busy;
  final VoidCallback onBorrow;
  final VoidCallback onViewLoan;

  @override
  Widget build(BuildContext context) {
    final outOfStock =
        book.copiesAvailable != null && book.copiesAvailable == 0;
    final Widget action;
    if (loan != null) {
      final color = loanStatusColor(context, loan!.status);
      action = Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Status pinjaman',
                  style: TextStyle(fontSize: 13, color: context.labelSecondary),
                ),
                Text(
                  loan!.statusLabel,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(96, 48)),
            onPressed: onViewLoan,
            child: const Text('Lihat'),
          ),
        ],
      );
    } else {
      action = SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: (outOfStock || busy) ? null : onBorrow,
          icon: busy
              ? const CupertinoActivityIndicator()
              : const Icon(CupertinoIcons.bookmark_fill, size: 20),
          label: Text(outOfStock ? 'Stok habis' : 'Pinjam buku'),
        ),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.isDark
                ? const Color(0xBD1D1D1F)
                : const Color(0xC7F9F9F9),
            border: Border(
              top: BorderSide(color: context.separator, width: 0.5),
            ),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: action,
            ),
          ),
        ),
      ),
    );
  }
}
