import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../services/reading_service.dart';
import '../utils/helpers.dart';
import '../widgets/state_views.dart';

/// Reads a digital book chapter by chapter, saving and resuming progress.
class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.book, ReadingService? service})
    : _service = service;

  final Book book;
  final ReadingService? _service;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late final ReadingService _service =
      widget._service ?? Get.find<ReadingService>();
  PageController? _pages;
  List<ChapterSummary> _chapters = const [];
  final Map<int, Future<Chapter>> _cache = {};
  bool _loading = true;
  String? _error;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final slug = widget.book.slug;
      final chapters = await _service.chapters(slug);
      var start = 0;
      try {
        final progress = await _service.progress(slug);
        start = chapters.indexWhere(
          (c) => c.position == progress.chapterPosition,
        );
        if (start < 0) start = 0;
      } catch (_) {}
      if (!mounted) return;
      _pages?.dispose();
      setState(() {
        _chapters = chapters;
        _current = start;
        _pages = PageController(initialPage: start);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = Helpers.errorText(e);
        _loading = false;
      });
    }
  }

  Future<Chapter> _chapter(int position) => _cache.putIfAbsent(
    position,
    () => _service.chapter(widget.book.slug, position).catchError((Object e) {
      _cache.remove(position);
      throw e;
    }),
  );

  void _onPageChanged(int index) {
    setState(() => _current = index);
    final total = _chapters.length;
    final percent = total == 0 ? 0 : (((index + 1) / total) * 100).round();
    // Progress is best effort; a failure must not interrupt reading.
    _service
        .saveProgress(widget.book.slug, _chapters[index].position, percent)
        .catchError((Object _) {});
  }

  void _goTo(int page) => _pages?.animateToPage(
    page,
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(book.title)),
        body: const Center(child: CupertinoActivityIndicator(radius: 14)),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: Text(book.title)),
        body: ErrorState(message: _error!, onRetry: _init),
      );
    }
    if (_chapters.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(book.title)),
        body: const EmptyState(
          icon: CupertinoIcons.book,
          title: 'Belum ada bab',
          message: 'Versi digital buku ini belum tersedia.',
        ),
      );
    }

    final total = _chapters.length;
    return Scaffold(
      backgroundColor: context.surface,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (_current + 1) / total),
            duration: const Duration(milliseconds: 300),
            builder: (context, value, _) =>
                LinearProgressIndicator(value: value, minHeight: 2),
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: total,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) =>
            _ChapterView(future: () => _chapter(_chapters[index].position)),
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
                      onPressed: _current > 0
                          ? () => _goTo(_current - 1)
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        '${_current + 1} / $total',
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
                      onPressed: _current < total - 1
                          ? () => _goTo(_current + 1)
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
}

class _ChapterView extends StatefulWidget {
  const _ChapterView({required this.future});

  final Future<Chapter> Function() future;

  @override
  State<_ChapterView> createState() => _ChapterViewState();
}

class _ChapterViewState extends State<_ChapterView> {
  late Future<Chapter> _future = widget.future();

  void _retry() => setState(() => _future = widget.future());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Chapter>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorState(
            message: Helpers.errorText(snapshot.error!),
            onRetry: _retry,
          );
        }
        final chapter = snapshot.data;
        if (chapter == null) {
          return const Center(child: CupertinoActivityIndicator(radius: 14));
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              children: [
                Text(
                  'BAB ${chapter.position}',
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
                  data: chapter.body,
                  style: {
                    'body': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontSize: FontSize(18),
                      lineHeight: const LineHeight(1.6),
                      color: context.label,
                    ),
                    'p': Style(margin: Margins.only(bottom: 16)),
                  },
                ),
              ],
            ),
          ),
        );
      },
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
