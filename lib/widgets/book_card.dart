import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/book.dart';
import 'app_ui.dart';
import 'ios_widgets.dart';

double _textScale(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

/// Vertical book card used by the home shelves and the catalogue grid. Cover
/// ratio is fixed at 2:3 and the text block has a fixed height, so every card
/// in a row is the same size whatever the title length.
class BookCard extends StatelessWidget {
  final Book book;
  final double width;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.book, this.width = 144, this.onTap});

  static double coverHeight(double width) => width * 1.5;

  /// Height of gap, title (2 lines), author and meta row for the text scale.
  static double textBlockHeight(BuildContext context) =>
      104 * _textScale(context);

  static double heightFor(BuildContext context, double width) =>
      coverHeight(width) + textBlockHeight(context);

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      semanticLabel: '${book.title}, ${book.author}',
      onTap: onTap ?? () => Get.toNamed(Routes.bookDetail, arguments: book),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(book: book, width: width, height: coverHeight(width)),
            const SizedBox(height: 12),
            Text(
              book.title,
              style: sansStyle(15, color: context.label, height: 20 / 15),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              book.author,
              style: AppText.caption(
                color: context.labelSecondary,
              ).copyWith(fontSize: 13, height: 18 / 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            _MetaRow(book: book),
          ],
        ),
      ),
    );
  }
}

/// Rating and availability on one line (compact), as used under shelf and grid
/// covers.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 24),
      child: Row(
        children: [
          if (book.rating != null) ...[
            RatingLine(book: book, showCount: false),
            const SizedBox(width: 8),
          ],
          Flexible(child: AvailabilityBadge(book: book, compact: true)),
        ],
      ),
    );
  }
}

/// Star rating in amber with tabular digits. Renders nothing without a rating.
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.book, this.showCount = true});

  final Book book;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final rating = book.rating;
    if (rating == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(CupertinoIcons.star_fill, size: 12, color: AppColors.amber),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.label,
            fontFeatures: kTabular,
          ),
        ),
        if (showCount && book.ratingCount > 0) ...[
          const SizedBox(width: 4),
          Text(
            '(${book.ratingCount})',
            style: TextStyle(
              fontSize: 12,
              color: context.labelSecondary,
              fontFeatures: kTabular,
            ),
          ),
        ],
      ],
    );
  }
}

/// "Tersedia" or "Dipinjam semua" badge. Renders nothing when the stock is
/// unknown. [compact] shortens the unavailable label for narrow cards.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({
    super.key,
    required this.book,
    this.compact = false,
  });

  final Book book;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final available = book.isAvailable;
    if (available == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: StatusBadge(
        compact: true,
        color: available ? context.successText : context.labelSecondary,
        icon: available
            ? CupertinoIcons.checkmark_circle_fill
            : CupertinoIcons.clock,
        label: available ? 'Tersedia' : (compact ? 'Habis' : 'Dipinjam semua'),
      ),
    );
  }
}

/// Horizontal row: 64 wide cover plus text. Used by the narrow catalogue
/// layout and favorites.
class BookListTile extends StatelessWidget {
  const BookListTile({super.key, required this.book, this.onTap});

  final Book book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      semanticLabel: '${book.title}, ${book.author}',
      onTap: onTap ?? () => Get.toNamed(Routes.bookDetail, arguments: book),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover(book: book, width: 64, height: 96),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (book.category.isNotEmpty) ...[
                  Text(
                    book.category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.overline(color: context.tint),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title3(color: context.label),
                ),
                const SizedBox(height: 2),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.callout(color: context.labelSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingLine(book: book),
                    AvailabilityBadge(book: book),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Adaptive book collection as a sliver, shared by catalogue and favorites:
/// list rows under 360 wide, 2 columns on phones, 3 to 6 on wider screens.
class SliverBookGrid extends StatelessWidget {
  const SliverBookGrid({super.key, required this.books});

  final List<Book> books;

  static const double margin = AppSpace.margin;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: margin),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final inner = constraints.crossAxisExtent;
          final screen = inner + margin * 2;
          if (screen < 360) {
            return SliverList.separated(
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(height: 20),
              itemBuilder: (_, i) => BookListTile(book: books[i]),
            );
          }
          const gap = 16.0;
          final cols = screen < 600
              ? 2
              : ((inner + gap) / (180 + gap)).floor().clamp(3, 6);
          final cardWidth = (inner - gap * (cols - 1)) / cols;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: gap,
              mainAxisSpacing: 24,
              mainAxisExtent: BookCard.heightFor(context, cardWidth),
            ),
            itemCount: books.length,
            itemBuilder: (_, i) => BookCard(book: books[i], width: cardWidth),
          );
        },
      ),
    );
  }
}

/// Book-cloth colours for generated covers.
const List<Color> kCoverCloths = [
  Color(0xFF193F2D), // forest
  Color(0xFF7A2630), // oxblood
  Color(0xFF25405E), // navy
  Color(0xFF8F5E12), // ochre
  Color(0xFF5B3A63), // plum
  Color(0xFF1F5F63), // teal
  Color(0xFF44505C), // slate
  Color(0xFFA4502F), // terracotta
];

/// Stable FNV-1a hash, so a book keeps its colour across runs and platforms.
int coverHash(String seed) {
  var h = 0x811C9DC5;
  for (final unit in seed.codeUnits) {
    h = ((h ^ unit) * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

Color coverClothFor(String seed) =>
    kCoverCloths[coverHash(seed) % kCoverCloths.length];

/// Book cover (2:3). Real artwork when [Book.coverUrl] loads (fades in over
/// the generated cover); otherwise a cloth-bound cover drawn from the title and
/// author. Always has a 3 px spine strip and the cover shadow.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    required this.width,
    required this.height,
    this.radius = AppRadius.cover,
    this.outline = false,
  });

  final Book? book;
  final double width;
  final double height;
  final double radius;

  /// Thin light edge, for covers on a dark panel.
  final bool outline;

  @override
  Widget build(BuildContext context) {
    final b = book;
    final url = b?.coverUrl ?? '';
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final k = (width / 120).clamp(0.5, 1.4);
    final generated = CustomPaint(
      size: Size(width, height),
      painter: GeneratedCoverPainter(
        title: b?.title ?? 'Buku',
        author: b?.author ?? '',
        seed: (b == null || (b.slug.isEmpty && b.title.isEmpty))
            ? 'buku'
            : (b.slug.isNotEmpty ? b.slug : b.title),
      ),
    );

    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: context.isDark
              ? null
              : [
                  BoxShadow(
                    color: const Color(0x1F192820),
                    blurRadius: 4 * k,
                    offset: Offset(0, 2 * k),
                  ),
                  BoxShadow(
                    color: const Color(0x2E192820),
                    blurRadius: 28 * k,
                    offset: Offset(0, 12 * k),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              generated,
              if (url.isNotEmpty)
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                  frameBuilder: (context, child, frame, sync) {
                    if (sync) return child;
                    return AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: child,
                    );
                  },
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              if (outline)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: const Color(0x55F6F4ED),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              // Spine: 3 px darker strip with a thin lit hinge beside it.
              const IgnorePointer(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 4,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 3,
                          child: ColoredBox(
                            color: Color(0x40000000),
                            child: SizedBox.expand(),
                          ),
                        ),
                        SizedBox(
                          width: 1,
                          child: ColoredBox(
                            color: Color(0x2EFFFFFF),
                            child: SizedBox.expand(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws a cloth-bound cover: title in serif, a thin ornament rule, author.
/// Drawn on a canvas so the title is not duplicated in the widget tree.
class GeneratedCoverPainter extends CustomPainter {
  GeneratedCoverPainter({
    required this.title,
    required this.author,
    required this.seed,
  });

  final String title;
  final String author;
  final String seed;

  static const _paper = Color(0xFFF6F2E9);

  @override
  void paint(Canvas canvas, Size size) {
    final cloth = coverClothFor(seed);
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = cloth);
    // Soft light from the top, like a printed cloth.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.black.withValues(alpha: 0.16),
          ],
        ).createShader(rect),
    );

    final w = size.width;
    final spine = w * 0.09;
    final padX = w * 0.14;
    final inner = w - spine - padX * 2;

    // Thin inset frame.
    final frame = Rect.fromLTRB(
      spine + w * 0.07,
      w * 0.07,
      w - w * 0.07,
      size.height - w * 0.07,
    );
    canvas.drawRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.006).clamp(0.6, 1.2)
        ..color = _paper.withValues(alpha: 0.35),
    );

    if (w < 80) {
      // Too small for text: just the initial.
      final letter = title.trim().isEmpty
          ? '?'
          : title.trim().characters.first.toUpperCase();
      final tp = _layout(
        letter,
        serifStyle(w * 0.5, color: _paper, height: 1),
        w,
        1,
      );
      tp.paint(
        canvas,
        Offset(
          spine + (w - spine - tp.width) / 2,
          (size.height - tp.height) / 2,
        ),
      );
      return;
    }

    final titleSize = (w * 0.115).clamp(11.0, 26.0);
    final authorSize = (w * 0.072).clamp(9.0, 15.0);
    final titlePainter = _layout(
      title,
      serifStyle(titleSize, color: _paper, height: 1.15),
      inner,
      4,
    );
    final authorPainter = author.trim().isEmpty
        ? null
        : _layout(
            author.toUpperCase(),
            TextStyle(
              fontFamily: kSans,
              fontSize: authorSize,
              fontWeight: FontWeight.w600,
              letterSpacing: authorSize * 0.08,
              color: _paper.withValues(alpha: 0.92),
              height: 1.2,
            ),
            inner,
            2,
          );

    final gap = size.height * 0.04;
    final ruleBlock = w * 0.07;
    final total =
        titlePainter.height +
        gap +
        ruleBlock +
        gap +
        (authorPainter?.height ?? 0);
    var y = ((size.height - total) / 2).clamp(frame.top + 4, size.height);
    final cx = spine + (w - spine) / 2;

    titlePainter.paint(canvas, Offset(cx - titlePainter.width / 2, y));
    y += titlePainter.height + gap;

    // Ornament: a thin rule with a small diamond in the middle.
    final rulePaint = Paint()
      ..color = _paper.withValues(alpha: 0.7)
      ..strokeWidth = (w * 0.008).clamp(0.7, 1.4);
    final half = inner * 0.22;
    final ry = y + ruleBlock / 2;
    final d = w * 0.018;
    canvas.drawLine(Offset(cx - half, ry), Offset(cx - d * 2.2, ry), rulePaint);
    canvas.drawLine(Offset(cx + d * 2.2, ry), Offset(cx + half, ry), rulePaint);
    canvas.drawPath(
      Path()
        ..moveTo(cx, ry - d)
        ..lineTo(cx + d, ry)
        ..lineTo(cx, ry + d)
        ..lineTo(cx - d, ry)
        ..close(),
      Paint()..color = _paper.withValues(alpha: 0.85),
    );
    y += ruleBlock + gap;

    authorPainter?.paint(canvas, Offset(cx - authorPainter.width / 2, y));
  }

  TextPainter _layout(
    String text,
    TextStyle style,
    double maxWidth,
    int lines,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: lines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    return tp;
  }

  @override
  bool shouldRepaint(GeneratedCoverPainter old) =>
      old.title != title || old.author != author || old.seed != seed;
}
