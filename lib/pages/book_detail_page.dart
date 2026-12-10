import 'dart:ui' show ImageFilter;

import 'package:buku_siap_pinjam/app/routes.dart';
import 'package:buku_siap_pinjam/widgets/book_card.dart';
import 'package:buku_siap_pinjam/widgets/chapter_item.dart';
import 'package:buku_siap_pinjam/widgets/ios_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../models/book.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final BookController bookController = Get.find<BookController>();
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: 340,
            backgroundColor: context.groupedBg,
            actions: [
              Obx(() {
                final isFavorite = authController.isBookFavorite(book.id);
                return IconButton(
                  tooltip: isFavorite
                      ? 'Hapus dari favorit'
                      : 'Simpan ke favorit',
                  icon: Icon(
                    isFavorite
                        ? CupertinoIcons.heart_fill
                        : CupertinoIcons.heart,
                    color: isFavorite ? AppColors.red : context.tint,
                  ),
                  onPressed: () {
                    if (authController.currentUser.value == null) {
                      AppToast.show('Masuk dulu untuk menyimpan favorit.');
                      return;
                    }
                    HapticFeedback.lightImpact();
                    if (isFavorite) {
                      authController.removeFromFavorites(book.id);
                    } else {
                      authController.addToFavorites(book.id);
                    }
                  },
                );
              }),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: _Hero(book: book),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Column(
                children: [
                  Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      color: context.labelSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _StatsRow(book: book)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 28),
              child: InsetGroup(
                header: 'Tentang buku',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _hasDescription(book.description)
                          ? book.description
                          : 'Belum ada deskripsi untuk buku ini.',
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 28),
              child: InsetGroup(
                header: 'Daftar isi · ${book.chapters.length} bab',
                dividerIndent: 60,
                children: [
                  for (var i = 0; i < book.chapters.length; i++)
                    ChapterItem(
                      chapter: book.chapters[i],
                      book: book,
                      isFirst: i == 0,
                      isLast: i == book.chapters.length - 1,
                      chapterIndex: i,
                    ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
      bottomNavigationBar: _ReadBar(
        onRead: () {
          if (bookController.canReadBook(book)) {
            Get.toNamed(
              Routes.reader,
              arguments: {'book': book, 'chapterIndex': 0},
            );
          } else {
            AppToast.show(
              'Buku ini belum bisa dibaca di aplikasi.',
              isError: true,
            );
          }
        },
      ),
    );
  }
}

bool _hasDescription(String text) {
  final t = text.trim().toLowerCase();
  return t.isNotEmpty && t != 'no description available';
}

class _Hero extends StatelessWidget {
  const _Hero({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final bg = context.groupedBg;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred cover as an ambient backdrop.
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Image.network(
            book.coverUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => ColoredBox(color: bg),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.withValues(alpha: 0.35), bg],
              stops: const [0.0, 0.92],
            ),
          ),
        ),
        Align(
          alignment: const Alignment(0, 0.55),
          child: BookCover(
            url: book.coverUrl,
            width: 150,
            height: 220,
            radius: 12,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Rating', book.rating.toStringAsFixed(1)),
      ('Halaman', '${book.pages}'),
      ('Pembaca', '${book.totalReaders}'),
      ('Kategori', book.category),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.surface,
          shape: squircle(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: IntrinsicHeight(
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    VerticalDivider(
                      width: 0.5,
                      thickness: 0.5,
                      indent: 6,
                      endIndent: 6,
                      color: context.separator,
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        children: [
                          Text(
                            items[i].$1.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                              color: context.labelSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: context.label,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky call to action on a translucent bar above the home indicator.
class _ReadBar extends StatelessWidget {
  const _ReadBar({required this.onRead});

  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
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
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onRead,
                  icon: const Icon(CupertinoIcons.book_fill, size: 20),
                  label: const Text('Baca sekarang'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
