import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../models/book.dart';
import '../widgets/ios_widgets.dart';

class ReaderPage extends StatefulWidget {
  final Book? book;
  final int initialChapter;

  const ReaderPage({super.key, required this.book, this.initialChapter = 0});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late PageController pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    final chapterCount = book?.chapters.length ?? 0;
    currentPage = chapterCount == 0
        ? 0
        : widget.initialChapter.clamp(0, chapterCount - 1);
    pageController = PageController(initialPage: currentPage);

    if (book != null && Get.isRegistered<AuthController>()) {
      Get.find<AuthController>().addToReadingHistory(book.id);
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    if (book == null || book.chapters.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Baca')),
        body: Center(
          child: Text(
            'Buku tidak ditemukan',
            style: TextStyle(fontSize: 17, color: context.labelSecondary),
          ),
        ),
      );
    }

    final total = book.chapters.length;

    return Scaffold(
      backgroundColor: context.surface,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Tampilan',
            icon: const Icon(CupertinoIcons.textformat_size),
            onPressed: () => _showReaderSettings(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (currentPage + 1) / total),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value, minHeight: 2),
          ),
        ),
      ),
      body: PageView.builder(
        controller: pageController,
        itemCount: total,
        onPageChanged: (index) => setState(() => currentPage = index),
        itemBuilder: (context, index) {
          final chapter = book.chapters[index];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                children: [
                  Text(
                    'BAB ${chapter.chapterNumber}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: context.tint,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chapter.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 16),
                  Html(
                    data: chapter.content,
                    style: {
                      'body': Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(18),
                        lineHeight: const LineHeight(1.6),
                        color: context.label,
                      ),
                      'p': Style(margin: Margins.only(bottom: 16)),
                      'h2': Style(display: Display.none),
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: ClipRect(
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
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    _ToolbarButton(
                      icon: CupertinoIcons.chevron_back,
                      label: 'Sebelumnya',
                      onPressed: currentPage > 0
                          ? () => _goTo(currentPage - 1)
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        '${currentPage + 1} / $total',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.labelSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    _ToolbarButton(
                      icon: CupertinoIcons.chevron_forward,
                      label: 'Berikutnya',
                      trailingIcon: true,
                      onPressed: currentPage < total - 1
                          ? () => _goTo(currentPage + 1)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showReaderSettings(BuildContext context) {
    void soon() {
      Navigator.of(context).pop();
      AppToast.show('Pengaturan tampilan akan hadir di versi berikutnya.');
    }

    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Tampilan bacaan'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: soon,
            child: const Text('Ukuran teks'),
          ),
          CupertinoActionSheetAction(
            onPressed: soon,
            child: const Text('Tema warna'),
          ),
          CupertinoActionSheetAction(
            onPressed: soon,
            child: const Text('Kecerahan'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.trailingIcon = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool trailingIcon;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? context.labelTertiary : context.tint;
    final iconWidget = Icon(icon, size: 20, color: color);
    final text = Text(label, style: TextStyle(fontSize: 17, color: color));
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      minimumSize: const Size(44, 44),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: trailingIcon
            ? [text, const SizedBox(width: 4), iconWidget]
            : [iconWidget, const SizedBox(width: 4), text],
      ),
    );
  }
}
