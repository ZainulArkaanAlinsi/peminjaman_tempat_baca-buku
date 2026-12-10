import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/book.dart';
import 'ios_widgets.dart';

/// Vertical book card used by the home rails and the catalogue grid. Cover
/// ratio is fixed at 2:3 and the text block has a fixed height, so every card
/// in a row is the same size whatever the title length.
class BookCard extends StatelessWidget {
  final Book book;
  final double width;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.book, this.width = 144, this.onTap});

  static double coverHeight(double width) => width * 1.5;

  /// Height of title, author, rating and badge rows for the current text scale.
  static double textBlockHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return 124 * scale;
  }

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
            const SizedBox(height: 10),
            SizedBox(
              height:
                  36 *
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
              child: Text(
                book.title,
                style: sansStyle(15, color: context.label, height: 1.2),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              book.author,
              style: TextStyle(fontSize: 13, color: context.labelSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            RatingLine(book: book),
            const SizedBox(height: 6),
            AvailabilityBadge(book: book),
          ],
        ),
      ),
    );
  }
}

/// Star rating in amber with tabular digits.
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final rating = book.rating;
    return SizedBox(
      height: 16,
      child: rating == null
          ? null
          : Row(
              children: [
                const Icon(
                  CupertinoIcons.star_fill,
                  size: 12,
                  color: AppColors.amber,
                ),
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
                if (book.ratingCount > 0) ...[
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
            ),
    );
  }
}

/// "Tersedia" or "Dipinjam semua" pill. Reserves its height when the stock is
/// unknown so cards stay aligned.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final available = book.isAvailable;
    if (available == null) return const SizedBox(height: 20);
    final fg = available ? context.successText : context.labelSecondary;
    final bg = available ? context.tintContainer : context.sunken;
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  available ? 'Tersedia' : 'Dipinjam semua',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fg,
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

/// Horizontal row used by favorites.
class BookListTile extends StatelessWidget {
  const BookListTile({super.key, required this.book, this.onTap});

  final Book book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      semanticLabel: '${book.title}, ${book.author}',
      onTap: onTap ?? () => Get.toNamed(Routes.bookDetail, arguments: book),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: sansStyle(17, color: context.label, height: 1.2),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.labelSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RatingLine(book: book),
                  const SizedBox(height: 6),
                  AvailabilityBadge(book: book),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Book-cloth colours for generated covers.
const List<Color> kCoverCloths = [
  Color(0xFF2F5D46), // forest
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

/// Book cover. Real artwork when [Book.coverUrl] loads (fades in over the
/// generated cover); otherwise a cloth-bound cover drawn from the title and
/// author. Always has a spine shadow and a soft drop shadow.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final Book? book;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final b = book;
    final url = b?.coverUrl ?? '';
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
              : const [
                  BoxShadow(
                    color: Color(0x290A0A0A),
                    blurRadius: 14,
                    offset: Offset(0, 5),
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
                          : const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                      child: child,
                    );
                  },
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              // Spine: dark band with a lit hinge line, over any artwork.
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      stops: const [0, 0.035, 0.05, 0.11, 0.2],
                      colors: [
                        const Color(0x59000000),
                        const Color(0x40000000),
                        Colors.white.withValues(alpha: 0.18),
                        const Color(0x14000000),
                        Colors.transparent,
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
