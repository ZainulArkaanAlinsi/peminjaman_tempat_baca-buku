import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../models/book.dart';
import '../widgets/book_card.dart';
import '../widgets/brand.dart';
import '../widgets/filter_pill.dart';
import '../widgets/state_views.dart';

/// Beranda tab: greeting and search, then featured and popular rails.
class HomePage extends StatelessWidget {
  HomePage({super.key});

  final BookController books = Get.find<BookController>();
  final AuthController auth = Get.find<AuthController>();
  final NotificationsController notifications =
      Get.find<NotificationsController>();

  void _openCategory(String slug) {
    books.setCategory(slug);
    Get.find<ShellController>().goTo(ShellController.catalog);
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        largeNavBar(
          context,
          'Beranda',
          trailing: _BellButton(notifications: notifications),
        ),
        CupertinoSliverRefreshControl(onRefresh: books.loadHome),
        SliverToBoxAdapter(child: _header(context)),
        Obx(() {
          if (books.homeLoading.value) {
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CupertinoActivityIndicator(radius: 14)),
            );
          }
          final empty = books.featured.isEmpty && books.popular.isEmpty;
          if (empty && books.homeError.value.isNotEmpty) {
            return SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorState(
                message: books.homeError.value,
                onRetry: books.loadHome,
              ),
            );
          }
          if (empty) {
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: CupertinoIcons.book,
                title: 'Belum ada buku',
                message: 'Koleksi perpustakaan akan muncul di sini.',
              ),
            );
          }
          return SliverList.list(
            children: [
              if (books.categories.isNotEmpty) _categories(context),
              if (books.featured.isNotEmpty)
                _shelf(context, 'Pilihan pustakawan', books.featured),
              if (books.popular.isNotEmpty) ...[
                const SizedBox(height: 16),
                _shelf(context, 'Populer', books.popular),
              ],
              SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
            ],
          );
        }),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final name =
                auth.currentUser.value?.name.split(' ').first ?? 'Pembaca';
            return Text(
              'Halo, $name. Mau baca apa hari ini?',
              style: TextStyle(fontSize: 15, color: context.labelSecondary),
            );
          }),
          const SizedBox(height: 12),
          SearchBox(
            onTap: () =>
                Get.find<ShellController>().goTo(ShellController.catalog),
          ),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context) {
    final list = books.categories;
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => FilterPill(
          label: list[i].name,
          selected: false,
          onTap: () => _openCategory(list[i].slug),
        ),
      ),
    );
  }

  Widget _shelf(BuildContext context, String title, List<Book> items) {
    const cardWidth = 144.0;
    const gap = 14.0;
    final height = BookCard.heightFor(context, cardWidth) + 6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
        SizedBox(
          height: height,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const SnapPhysics(itemExtent: cardWidth + gap),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(right: gap),
              child: BookCard(book: items[i], width: cardWidth),
            ),
          ),
        ),
      ],
    );
  }
}

/// Horizontal rail physics that settles on a card edge.
class SnapPhysics extends ScrollPhysics {
  const SnapPhysics({required this.itemExtent, super.parent});

  final double itemExtent;

  @override
  SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      SnapPhysics(itemExtent: itemExtent, parent: buildParent(ancestor));

  double _target(ScrollMetrics position, double velocity, Tolerance tol) {
    var page = position.pixels / itemExtent;
    if (velocity < -tol.velocity) {
      page = page.floorToDouble();
    } else if (velocity > tol.velocity) {
      page = page.ceilToDouble();
    } else {
      page = page.roundToDouble();
    }
    return (page * itemExtent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tol = toleranceFor(position);
    final target = _target(position, velocity, tol);
    if ((target - position.pixels).abs() < tol.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tol,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.notifications});

  final NotificationsController notifications;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Notifikasi',
      button: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
        onPressed: () => Get.toNamed(Routes.notifications),
        child: Obx(
          () => Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(CupertinoIcons.bell, color: context.tint),
              if (notifications.unread.value > 0)
                Positioned(
                  top: -6,
                  right: -8,
                  child: CountBadge(count: notifications.unread.value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
