import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../models/book.dart';
import 'ios_widgets.dart';

/// Vertical card for horizontal shelves.
class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.book, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      semanticLabel: '${book.title}, ${book.author}',
      onTap: onTap ?? () => Get.toNamed(Routes.bookDetail, arguments: book),
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(url: book.coverUrl, width: 150, height: 210),
            const SizedBox(height: 10),
            Text(
              book.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: context.label,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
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
          ],
        ),
      ),
    );
  }
}

/// Star rating and availability in one compact line.
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12,
      color: context.labelSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final available = book.isAvailable;
    return Row(
      children: [
        if (book.rating != null) ...[
          const Icon(
            CupertinoIcons.star_fill,
            size: 12,
            color: AppColors.orange,
          ),
          const SizedBox(width: 3),
          Text(book.rating!.toStringAsFixed(1), style: style),
          const SizedBox(width: 8),
        ],
        if (available != null)
          Flexible(
            child: Text(
              available ? 'Tersedia' : 'Dipinjam semua',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(
                color: available ? context.successText : null,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

/// Horizontal row used by the catalogue and favorites.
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
            BookCover(url: book.coverUrl, width: 64, height: 92, radius: 8),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: context.label,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color: context.labelSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  RatingLine(book: book),
                  if (book.stockLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      book.stockLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.labelSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Book cover with continuous corners, a soft ambient shadow in light mode
/// and a quiet placeholder while loading or when the image fails.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.radius = 10,
  });

  final String url;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: context.isDark ? AppColors.elevatedDark : AppColors.tertiaryBg,
      child: Center(
        child: Icon(
          CupertinoIcons.book,
          size: 32,
          color: context.labelTertiary,
        ),
      ),
    );

    return Container(
      width: width,
      height: height,
      decoration: ShapeDecoration(
        shape: squircle(radius),
        shadows: context.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        child: url.isEmpty
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                width: width,
                height: height,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return ColoredBox(
                    color: context.isDark
                        ? AppColors.elevatedDark
                        : AppColors.tertiaryBg,
                    child: const Center(child: CupertinoActivityIndicator()),
                  );
                },
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
