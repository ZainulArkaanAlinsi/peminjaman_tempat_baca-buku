import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../models/book.dart';
import 'ios_widgets.dart';

/// One chapter row, meant to sit inside an [InsetGroup].
class ChapterItem extends StatelessWidget {
  final Chapter chapter;
  final Book book;
  final bool isFirst;
  final bool isLast;
  final int chapterIndex;

  const ChapterItem({
    super.key,
    required this.chapter,
    required this.book,
    this.isFirst = false,
    this.isLast = false,
    this.chapterIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GroupRow(
      title: chapter.title,
      subtitle: _preview(chapter.content),
      leading: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.tint.withValues(alpha: 0.12),
          shape: squircle(8),
        ),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: Text(
              '${chapter.chapterNumber}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: context.tint,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
      onTap: () => Get.toNamed(
        Routes.reader,
        arguments: {'book': book, 'chapterIndex': chapterIndex},
      ),
    );
  }

  String _preview(String content) {
    final clean = content
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return clean.length > 90 ? '${clean.substring(0, 90)}…' : clean;
  }
}
