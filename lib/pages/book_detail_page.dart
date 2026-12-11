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
import '../widgets/app_ui.dart';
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
    final ok = await showAppConfirm(
      title: 'Pinjam "${book.title}"?',
      message: BookDetailController.rulesText,
      confirmLabel: 'Ajukan pinjam',
    );
    if (ok) await controller.borrow();
  }

  void _read(Book book) => Get.toNamed(Routes.reader, arguments: book);

  Future<void> _writeReview() async {
    final existing = controller.myReview;
    final result = await showAppSheet<(int, String)>(
      context,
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
      final description = _text(book.description) ?? _text(book.excerpt);
      return Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                CupertinoSliverRefreshControl(onRefresh: controller.load),
                SliverToBoxAdapter(child: _Hero(book: book)),
                SliverToBoxAdapter(child: _Facts(book: book)),
                if (description != null)
                  SliverToBoxAdapter(
                    child: _Section(
                      title: 'Tentang buku',
                      child: _ExpandableText(text: description),
                    ),
                  ),
                if (book.hasDigital)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.margin,
                        AppSpace.x2,
                        AppSpace.margin,
                        0,
                      ),
                      child: InfoCard(
                        onTap: () => _read(book),
                        semanticLabel: 'Baca online',
                        child: Row(
                          children: [
                            SquircleIcon(
                              icon: CupertinoIcons.book_fill,
                              color: context.tint,
                              size: 44,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Baca online',
                                    style: AppText.title3(color: context.label),
                                  ),
                                  Text(
                                    'Buku ini punya versi digital.',
                                    style: AppText.caption(
                                      color: context.labelSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              CupertinoIcons.chevron_forward,
                              size: 15,
                              color: context.labelTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(child: _info(context, book)),
                SliverToBoxAdapter(child: _reviews(context, book)),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  MediaQuery.paddingOf(context).top + 8,
                  12,
                  0,
                ),
                child: Row(
                  children: [
                    HeaderIconButton(
                      icon: CupertinoIcons.back,
                      label: 'Kembali',
                      onPressed: () => Get.back<void>(),
                    ),
                    const Spacer(),
                    HeaderIconButton(
                      icon: book.isFavorite
                          ? CupertinoIcons.heart_fill
                          : CupertinoIcons.heart,
                      label: book.isFavorite
                          ? 'Hapus dari favorit'
                          : 'Simpan ke favorit',
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        controller.toggleFavorite();
                      },
                    ),
                  ],
                ),
              ),
            ),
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
      padding: const EdgeInsets.only(top: AppSpace.x2),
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
                  style: AppText.body(
                    color: context.labelSecondary,
                  ).copyWith(fontFeatures: kTabular),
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
      padding: const EdgeInsets.only(top: AppSpace.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: book.ratingCount > 0
                ? 'Ulasan (${book.ratingCount})'
                : 'Ulasan',
          ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
              child: Text(
                'Belum ada ulasan. Jadilah yang pertama.',
                style: AppText.body(color: context.labelSecondary),
              ),
            ),
          for (final r in list)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.margin,
                0,
                AppSpace.margin,
                12,
              ),
              child: _ReviewTile(review: r),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.margin,
              4,
              AppSpace.margin,
              0,
            ),
            child: AppButton(
              label: mine == null ? 'Tulis ulasan' : 'Ubah ulasanmu',
              icon: CupertinoIcons.star,
              style: AppButtonStyle.secondary,
              onPressed: _writeReview,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.margin,
        AppSpace.x2,
        AppSpace.margin,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            padding: const EdgeInsets.only(bottom: 8),
          ),
          child,
        ],
      ),
    );
  }
}

/// Description clamped to a few lines with a "Selengkapnya" toggle when long.
class _ExpandableText extends StatefulWidget {
  const _ExpandableText({required this.text});

  final String text;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  static const _lines = 5;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = AppText.body(color: context.label).copyWith(height: 1.55);
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: _lines,
        )..layout(maxWidth: c.maxWidth);
        final overflows = painter.didExceedMaxLines;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _open ? null : _lines,
              overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (overflows)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: Text(
                      _open ? 'Lebih sedikit' : 'Selengkapnya',
                      style: AppText.label(color: context.tint),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.isMine ? 'Kamu' : (review.author ?? 'Anggota'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title3(
                    color: context.label,
                  ).copyWith(fontSize: 15),
                ),
              ),
              _Stars(rating: review.rating),
            ],
          ),
          if (review.body != null && review.body!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(review.body!, style: AppText.body(color: context.label)),
          ],
          const SizedBox(height: 6),
          Text(
            Helpers.timeAgo(review.createdAt),
            style: AppText.caption(color: context.labelSecondary),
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
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.margin,
          4,
          AppSpace.margin,
          AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ulasanmu', style: AppText.title2(color: context.label)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => rating = i),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(
                        i <= rating
                            ? CupertinoIcons.star_fill
                            : CupertinoIcons.star,
                        size: 30,
                        color: AppColors.amber,
                        semanticLabel: '$i bintang',
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: body,
              minLines: 3,
              maxLines: 5,
              maxLength: 2000,
              decoration: const InputDecoration(
                hintText: 'Ceritakan pendapatmu (opsional)',
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Kirim',
              onPressed: rating == 0
                  ? null
                  : () => Navigator.of(context).pop((rating, body.text)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cover on a wash of its own cloth colour, then the title block.
class _Hero extends StatelessWidget {
  const _Hero({required this.book});

  final Book book;

  static bool _has(String? s) => s != null && s.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final rating = book.rating;
    final seed = book.slug.isNotEmpty ? book.slug : book.title;
    final wash = Color.alphaBlend(
      coverClothFor(seed).withValues(alpha: context.isDark ? 0.28 : 0.17),
      context.groupedBg,
    );
    final screenW = MediaQuery.sizeOf(context).width;
    final coverW = (screenW * 0.5).clamp(168.0, 200.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: wash,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 64,
              bottom: 32,
            ),
            child: Center(
              child: BookCover(
                book: book,
                width: coverW,
                height: coverW * 1.5,
                radius: AppRadius.cover,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.margin,
            AppSpace.x2,
            AppSpace.margin,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (book.category.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    book.category.toUpperCase(),
                    style: AppText.overline(color: context.tint),
                  ),
                ),
              Semantics(
                header: true,
                child: Text(
                  book.title,
                  style: AppText.title1(color: context.label),
                ),
              ),
              if (_has(book.subtitle)) ...[
                const SizedBox(height: 4),
                Text(
                  book.subtitle!.trim(),
                  style: AppText.body(color: context.labelSecondary),
                ),
              ],
              if (book.author.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  book.author,
                  style: AppText.title3(
                    color: context.labelSecondary,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ],
              if (rating != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  label: 'Rating ${rating.toStringAsFixed(1)} dari 5',
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.star_fill,
                          size: 16,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: context.label,
                            fontFeatures: kTabular,
                          ),
                        ),
                        if (book.ratingCount > 0)
                          Flexible(
                            child: Text(
                              '  ·  ${book.ratingCount} ulasan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.callout(
                                color: context.labelSecondary,
                              ).copyWith(fontFeatures: kTabular),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (book.stockLabel != null) ...[
                const SizedBox(height: 12),
                _StockLine(book: book),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Stock sentence with a status icon, e.g. "2 dari 3 eksemplar tersedia".
class _StockLine extends StatelessWidget {
  const _StockLine({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final ok = book.isAvailable == true;
    final color = ok ? context.successText : context.labelSecondary;
    return Row(
      children: [
        Icon(
          ok ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.clock,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            book.stockLabel!,
            style: AppText.callout(
              color: color,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// Pages / stock / year strip. Only facts the API returned are shown.
class _Facts extends StatelessWidget {
  const _Facts({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String)>[
      if (book.pages != null) ('Halaman', '${book.pages}'),
      if (book.copiesAvailable != null)
        ('Stok', '${book.copiesAvailable}/${book.copiesTotal ?? '-'}'),
      if (book.publishedYear != null) ('Terbit', '${book.publishedYear}'),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.margin,
        AppSpace.x2,
        AppSpace.margin,
        0,
      ),
      child: InfoCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) VerticalDivider(width: 1, color: context.separator),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        items[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sansStyle(
                          19,
                          color: context.label,
                        ).copyWith(fontFeatures: kTabular),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption(color: context.labelSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom bar: availability plus the borrow button, or the status of
/// the loan the member already has. It is the Scaffold bottom bar of a pushed
/// route, so it always sits above the safe area and never under the tab bar.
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
    final Widget status;
    final Widget action;
    if (loan != null) {
      final color = loanStatusColor(context, loan!.status);
      status = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Status pinjaman',
            style: AppText.caption(color: context.labelSecondary),
          ),
          Text(
            loan!.statusLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: sansStyle(15, weight: FontWeight.w700, color: color),
          ),
        ],
      );
      action = AppButton(label: 'Lihat', onPressed: onViewLoan);
    } else {
      final available = book.isAvailable;
      status = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            available == null
                ? 'Peminjaman'
                : (available ? 'Tersedia' : 'Dipinjam semua'),
            style: sansStyle(
              15,
              weight: FontWeight.w700,
              color: available == false
                  ? context.labelSecondary
                  : context.successText,
            ),
          ),
          if (book.copiesAvailable != null && book.copiesTotal != null)
            Text(
              '${book.copiesAvailable}/${book.copiesTotal} eksemplar',
              style: AppText.caption(
                color: context.labelSecondary,
              ).copyWith(fontFeatures: kTabular),
            ),
        ],
      );
      action = AppButton(
        label: outOfStock ? 'Stok habis' : 'Pinjam buku',
        icon: outOfStock ? null : CupertinoIcons.bookmark_fill,
        loading: busy,
        onPressed: outOfStock ? null : onBorrow,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(top: BorderSide(color: context.separator)),
        boxShadow: context.cardShadow,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.margin,
            12,
            AppSpace.margin,
            4,
          ),
          child: Row(
            children: [
              Expanded(child: status),
              const SizedBox(width: 12),
              Flexible(flex: 2, child: action),
            ],
          ),
        ),
      ),
    );
  }
}
