import 'package:buku_siap_pinjam/widgets/book_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../models/book.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final BookController bookController = Get.find<BookController>();
  final AuthController authController = Get.find<AuthController>();
  final TextEditingController searchController = TextEditingController();

  bool get _isFiltered =>
      bookController.selectedCategory.value != 'Semua' ||
      bookController.searchQuery.value.isNotEmpty;

  void _resetFilters() {
    searchController.clear();
    bookController.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Pustaka'),
            backgroundColor: context.isDark
                ? const Color(0xBD1D1D1F)
                : const Color(0xC7F9F9F9),
            border: Border(
              bottom: BorderSide(color: context.separator, width: 0.5),
            ),
            trailing: _ProfileButton(authController: authController),
          ),
          CupertinoSliverRefreshControl(onRefresh: bookController.loadBooks),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() {
                    final name =
                        authController.currentUser.value?.name
                            .split(' ')
                            .first ??
                        'Pembaca';
                    return Text(
                      'Halo, $name. Mau baca apa hari ini?',
                      style: TextStyle(
                        fontSize: 15,
                        color: context.labelSecondary,
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  CupertinoSearchTextField(
                    controller: searchController,
                    placeholder: 'Judul atau penulis',
                    onChanged: bookController.searchBooks,
                    onSuffixTap: _resetSearch,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildCategories(context)),
          Obx(() {
            if (bookController.isLoading.value &&
                bookController.allBooks.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CupertinoActivityIndicator(radius: 14)),
              );
            }

            final books = bookController.filteredBooks.toList();
            if (books.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(context),
              );
            }

            final newest = [...books]
              ..sort((a, b) => b.publishedDate.compareTo(a.publishedDate));

            return SliverList.list(
              children: [
                _buildSection(context, 'Populer', books),
                const SizedBox(height: 28),
                _buildSection(context, 'Terbaru', newest.take(10).toList()),
                SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
              ],
            );
          }),
        ],
      ),
    );
  }

  void _resetSearch() {
    searchController.clear();
    bookController.searchBooks('');
  }

  Widget _buildCategories(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Obx(() {
        final categories = bookController.categories;
        final selected = bookController.selectedCategory.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = selected == category;
            return _CategoryPill(
              label: category,
              selected: isSelected,
              onTap: () {
                HapticFeedback.selectionClick();
                bookController.filterByCategory(category);
              },
            );
          },
        );
      }),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Book> books) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              if (_isFiltered)
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(44, 44),
                  onPressed: _resetFilters,
                  child: Text(
                    'Tampilkan semua',
                    style: TextStyle(fontSize: 15, color: context.tint),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) => BookCard(book: books[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.book, size: 56, color: context.labelTertiary),
          const SizedBox(height: 16),
          Text(
            'Buku tidak ditemukan',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Coba kata kunci lain atau pilih kategori yang berbeda.',
            style: TextStyle(fontSize: 15, color: context.labelSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          CupertinoButton.filled(
            borderRadius: BorderRadius.circular(999),
            padding: const EdgeInsets.symmetric(horizontal: 22),
            onPressed: _resetFilters,
            child: const Text('Reset pencarian'),
          ),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.authController});

  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Profil',
      button: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
        onPressed: () => Get.toNamed(Routes.profile),
        child: Obx(() {
          final name = authController.currentUser.value?.name ?? '';
          final initial = name.isEmpty
              ? ''
              : name.characters.first.toUpperCase();
          return CircleAvatar(
            radius: 16,
            backgroundColor: context.tint.withValues(alpha: 0.15),
            child: initial.isEmpty
                ? Icon(
                    CupertinoIcons.person_fill,
                    size: 18,
                    color: context.tint,
                  )
                : Text(
                    initial,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.tint,
                    ),
                  ),
          );
        }),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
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
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: selected ? context.tint : context.surface,
              borderRadius: BorderRadius.circular(999),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? Colors.white : context.label,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
