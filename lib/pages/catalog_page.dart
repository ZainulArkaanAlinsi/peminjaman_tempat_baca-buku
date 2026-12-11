import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import '../controllers/book_controller.dart';
import '../widgets/app_ui.dart';
import '../widgets/book_card.dart';
import '../widgets/brand.dart';
import '../widgets/filter_pill.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/state_views.dart';

/// Katalog tab: search, category chips, filter and sort sheets, adaptive grid.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

const Map<String, String> kSortLabels = {
  'newest': 'Terbaru',
  'popular': 'Terpopuler',
  'rating': 'Rating tertinggi',
  'title': 'Judul A-Z',
};

class _CatalogPageState extends State<CatalogPage> {
  final BookController controller = Get.find<BookController>();
  final TextEditingController _search = TextEditingController();
  Worker? _queryWorker;

  @override
  void initState() {
    super.initState();
    _search.text = controller.query.value;
    // Keep the field in sync when filters are reset elsewhere.
    _queryWorker = ever<String>(controller.query, (q) {
      if (_search.text != q) _search.text = q;
    });
  }

  @override
  void dispose() {
    _queryWorker?.dispose();
    _search.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 400) controller.loadMore();
    return false;
  }

  Future<void> _openSort() => showAppSheet<void>(
    context,
    builder: (_) => _SortSheet(controller: controller),
  );

  Future<void> _openFilter() => showAppSheet<void>(
    context,
    builder: (_) => _FilterSheet(controller: controller),
  );

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: controller.loadBooks),
          const SliverToBoxAdapter(
            child: ScreenHeader(
              title: 'Katalog',
              subtitle: 'Cari dan pinjam dari koleksi perpustakaan',
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
              child: SearchBox(
                controller: _search,
                onChanged: controller.search,
                onClear: () => controller.search(''),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _controls(context)),
          SliverToBoxAdapter(child: _categoryChips(context)),
          SliverToBoxAdapter(child: _resultLine(context)),
          Obx(() {
            if (controller.isLoading.value && controller.books.isEmpty) {
              return const SliverToBoxAdapter(child: GridSkeleton());
            }
            if (controller.books.isEmpty && controller.error.value.isNotEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorState(
                  message: controller.error.value,
                  onRetry: controller.loadBooks,
                ),
              );
            }
            if (controller.books.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: CupertinoIcons.book,
                  title: 'Buku tidak ditemukan',
                  message: 'Coba kata kunci lain atau ubah filter.',
                  actionLabel: controller.isFiltered ? 'Reset pencarian' : null,
                  onAction: controller.resetFilters,
                ),
              );
            }
            return SliverBookGrid(books: controller.books.toList());
          }),
          SliverToBoxAdapter(
            child: Obx(
              () => Padding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  16,
                  0,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: controller.isLoadingMore.value
                    ? const Center(child: CupertinoActivityIndicator())
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Filter and sort buttons.
  Widget _controls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.margin,
        12,
        AppSpace.margin,
        0,
      ),
      child: Obx(() {
        final active =
            (controller.category.value.isNotEmpty ? 1 : 0) +
            (controller.onlyAvailable.value ? 1 : 0);
        return Row(
          children: [
            Expanded(
              child: _ControlButton(
                icon: CupertinoIcons.slider_horizontal_3,
                label: active == 0 ? 'Filter' : 'Filter ($active)',
                highlighted: active > 0,
                onTap: _openFilter,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ControlButton(
                icon: CupertinoIcons.arrow_up_arrow_down,
                label: kSortLabels[controller.sort.value] ?? 'Urutkan',
                onTap: _openSort,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _categoryChips(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Obx(() {
        final cats = controller.categories;
        final selected = controller.category.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.margin,
            4,
            AppSpace.margin,
            4,
          ),
          children: [
            FilterPill(
              label: 'Semua',
              selected: selected.isEmpty,
              onTap: () => controller.setCategory(''),
            ),
            for (final c in cats) ...[
              const SizedBox(width: 8),
              FilterPill(
                label: c.name,
                selected: selected == c.slug,
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.setCategory(selected == c.slug ? '' : c.slug);
                },
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _resultLine(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.margin,
        4,
        AppSpace.margin,
        14,
      ),
      child: Obx(() {
        final n = controller.total.value ?? controller.books.length;
        final loading = controller.isLoading.value && controller.books.isEmpty;
        return Row(
          children: [
            Expanded(
              child: Text(
                loading ? 'Memuat buku...' : '$n buku',
                style: AppText.callout(
                  color: context.labelSecondary,
                ).copyWith(fontFeatures: kTabular),
              ),
            ),
            if (controller.isFiltered)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: controller.resetFilters,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      'Reset',
                      style: AppText.label(color: context.tint),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

/// White button with icon and label used for the filter and sort controls.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: highlighted ? context.tintContainer : context.surface,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(
                color: highlighted ? context.tint : context.separator,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: context.tint),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label(color: context.label),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 12,
                  color: context.labelSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        header: true,
        child: Text(text, style: AppText.title2(color: context.label)),
      ),
    );
  }
}

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.controller});

  final BookController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.margin,
          4,
          AppSpace.margin,
          AppSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetTitle('Urutkan'),
            Obx(
              () => Column(
                children: [
                  for (final e in kSortLabels.entries)
                    _OptionRow(
                      label: e.value,
                      selected: controller.sort.value == e.key,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                        controller.setSort(e.key);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppText.body(color: context.label).copyWith(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 22, color: context.tint),
            ],
          ),
        ),
      ),
    );
  }
}

/// Availability toggle and category chips in a draft state; applied together.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.controller});

  final BookController controller;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late bool _available = widget.controller.onlyAvailable.value;
  late String _category = widget.controller.category.value;

  void _apply() {
    final c = widget.controller;
    Navigator.of(context).pop();
    if (c.onlyAvailable.value != _available) c.setAvailable(_available);
    if (c.category.value != _category) c.setCategory(_category);
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.controller.categories;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.margin,
          4,
          AppSpace.margin,
          AppSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetTitle('Filter'),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hanya yang tersedia',
                                style: AppText.title3(
                                  color: context.label,
                                ).copyWith(fontSize: 15),
                              ),
                              Text(
                                'Sembunyikan buku yang sedang dipinjam semua.',
                                style: AppText.caption(
                                  color: context.labelSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Switch.adaptive(
                          value: _available,
                          activeTrackColor: context.tint,
                          onChanged: (v) => setState(() => _available = v),
                        ),
                      ],
                    ),
                    if (cats.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        'KATEGORI',
                        style: AppText.overline(color: context.labelSecondary),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterPill(
                            label: 'Semua',
                            selected: _category.isEmpty,
                            onTap: () => setState(() => _category = ''),
                          ),
                          for (final c in cats)
                            FilterPill(
                              label: c.name,
                              selected: _category == c.slug,
                              onTap: () => setState(() => _category = c.slug),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            AppButton(label: 'Terapkan', onPressed: _apply),
            if (_available || _category.isNotEmpty) ...[
              const SizedBox(height: 4),
              AppButton(
                label: 'Hapus filter',
                style: AppButtonStyle.ghost,
                onPressed: () => setState(() {
                  _available = false;
                  _category = '';
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
