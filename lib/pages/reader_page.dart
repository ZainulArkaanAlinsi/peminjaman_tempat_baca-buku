import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../services/reading_service.dart';
import '../utils/helpers.dart';
import '../widgets/app_ui.dart';
import '../widgets/filter_pill.dart';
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
  double _fontSize = 18;
  static const _fontSizes = <(String, double)>[
    ('Kecil', 16),
    ('Sedang', 18),
    ('Besar', 21),
    ('Sangat besar', 24),
  ];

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
      backgroundColor: context.groupedBg,
      appBar: AppBar(
        backgroundColor: context.groupedBg,
        centerTitle: false,
        titleSpacing: 0,
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Daftar bab',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(CupertinoIcons.list_bullet),
            onPressed: _openChapters,
          ),
          IconButton(
            tooltip: 'Ukuran teks',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(CupertinoIcons.textformat_size),
            onPressed: _openTextSize,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (_current + 1) / total),
            duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                ? Duration.zero
                : const Duration(milliseconds: 300),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 3,
              backgroundColor: context.tintContainer,
            ),
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: total,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) => _ChapterView(
          fontSize: _fontSize,
          future: () => _chapter(_chapters[index].position),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.surface,
          border: Border(top: BorderSide(color: context.separator)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _ToolbarButton(
                        icon: CupertinoIcons.chevron_back,
                        label: 'Sebelumnya',
                        onPressed: _current > 0
                            ? () => _goTo(_current - 1)
                            : null,
                      ),
                    ),
                  ),
                ),
                Text(
                  '${_current + 1} / $total',
                  textAlign: TextAlign.center,
                  style: AppText.callout(
                    color: context.labelSecondary,
                  ).copyWith(fontFeatures: kTabular),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _ToolbarButton(
                        icon: CupertinoIcons.chevron_forward,
                        label: 'Berikutnya',
                        trailingIcon: true,
                        onPressed: _current < total - 1
                            ? () => _goTo(_current + 1)
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openChapters() async {
    final picked = await showAppSheet<int>(
      context,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.margin,
                  4,
                  AppSpace.margin,
                  8,
                ),
                child: Text(
                  'Daftar bab',
                  style: AppText.title2(color: ctx.label),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _chapters.length,
                  itemBuilder: (_, i) {
                    final c = _chapters[i];
                    final current = i == _current;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(ctx).pop(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.margin,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '${c.position}',
                                  style: AppText.callout(
                                    color: ctx.labelSecondary,
                                  ).copyWith(fontFeatures: kTabular),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  c.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(color: ctx.label)
                                      .copyWith(
                                        fontWeight: current
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                      ),
                                ),
                              ),
                              if (current)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: ctx.tint,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != _current) _goTo(picked);
  }

  Future<void> _openTextSize() => showAppSheet<void>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.margin,
            4,
            AppSpace.margin,
            AppSpace.x2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ukuran teks', style: AppText.title2(color: ctx.label)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _fontSizes)
                    FilterPill(
                      label: s.$1,
                      selected: _fontSize == s.$2,
                      onTap: () {
                        setState(() => _fontSize = s.$2);
                        setSheet(() {});
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ChapterView extends StatefulWidget {
  const _ChapterView({required this.future, required this.fontSize});

  final Future<Chapter> Function() future;
  final double fontSize;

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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              children: [
                Text(
                  'BAB ${chapter.position}',
                  style: AppText.overline(color: context.tint),
                ),
                const SizedBox(height: 8),
                Text(
                  chapter.title,
                  style: AppText.title1(color: context.label),
                ),
                const SizedBox(height: 20),
                Html(
                  data: chapter.body,
                  style: {
                    'body': Style(
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                      fontFamily: kSans,
                      fontSize: FontSize(widget.fontSize),
                      lineHeight: const LineHeight(1.65),
                      color: context.label,
                    ),
                    'p': Style(margin: Margins.only(bottom: 18)),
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
    final iconWidget = Icon(icon, size: 18, color: color);
    final text = Text(label, style: AppText.label(color: color));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: trailingIcon
                ? [text, const SizedBox(width: 4), iconWidget]
                : [iconWidget, const SizedBox(width: 4), text],
          ),
        ),
      ),
    );
  }
}
