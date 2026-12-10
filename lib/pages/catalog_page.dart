import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/book_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/brand.dart';
import '../widgets/filter_pill.dart';
import '../widgets/state_views.dart';

/// Katalog tab: search, category and availability filters, infinite grid.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final BookController controller = Get.find<BookController>();
  final TextEditingController _search = TextEditingController();
  Worker? _queryWorker;

  static const _sorts = {
    'newest': 'Terbaru',
    'popular': 'Terpopuler',
    'rating': 'Rating tertinggi',
    'title': 'Judul A-Z',
  };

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

  void _pickSort() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Urutkan'),
        actions: [
          for (final e in _sorts.entries)
            CupertinoActionSheetAction(
              isDefaultAction: controller.sort.value == e.key,
              onPressed: () {
                Navigator.of(ctx).pop();
                controller.setSort(e.key);
              },
              child: Text(e.value),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Batal'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          largeNavBar(context, 'Katalog'),
          CupertinoSliverRefreshControl(onRefresh: controller.loadBooks),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchBox(
                controller: _search,
                onChanged: controller.search,
                onClear: () {
                  _search.clear();
                  controller.search('');
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: _filters(context)),
          Obx(() {
            if (controller.isLoading.value && controller.books.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CupertinoActivityIndicator(radius: 14)),
              );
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
            final items = controller.books.toList();
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  // 2 columns on phones, more as the screen widens.
                  const gap = 14.0;
                  final inner = constraints.crossAxisExtent;
                  final cols = ((inner + gap) / (170 + gap)).floor().clamp(
                    2,
                    6,
                  );
                  final cardWidth = (inner - gap * (cols - 1)) / cols;
                  return SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: 22,
                      mainAxisExtent: BookCard.heightFor(context, cardWidth),
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) =>
                        BookCard(book: items[i], width: cardWidth),
                  );
                },
              ),
            );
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

  Widget _filters(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Obx(() {
        final cats = controller.categories;
        final selected = controller.category.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          children: [
            FilterPill(
              label: 'Tersedia',
              selected: controller.onlyAvailable.value,
              onTap: () {
                HapticFeedback.selectionClick();
                controller.setAvailable(!controller.onlyAvailable.value);
              },
            ),
            const SizedBox(width: 8),
            FilterPill(
              label: 'Urut: ${_sorts[controller.sort.value] ?? ''}',
              selected: false,
              onTap: _pickSort,
            ),
            const SizedBox(width: 8),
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
}
