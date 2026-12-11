import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../controllers/loans_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../utils/helpers.dart';
import '../widgets/app_ui.dart';
import '../widgets/book_card.dart';
import '../widgets/brand.dart';
import '../widgets/filter_pill.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/state_views.dart';

/// Beranda tab: header with greeting, search, featured book, quick actions,
/// categories and shelves. Everything shown comes from the API.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BookController books = Get.find<BookController>();
  final AuthController auth = Get.find<AuthController>();
  final NotificationsController notifications =
      Get.find<NotificationsController>();
  final TextEditingController _search = TextEditingController();
  final GlobalKey _digitalKey = GlobalKey();
  Worker? _queryWorker;

  @override
  void initState() {
    super.initState();
    _search.text = books.query.value;
    _queryWorker = ever<String>(books.query, (q) {
      if (_search.text != q) _search.text = q;
    });
  }

  @override
  void dispose() {
    _queryWorker?.dispose();
    _search.dispose();
    super.dispose();
  }

  ShellController get _shell => Get.find<ShellController>();

  void _openCategory(String slug) {
    books.setCategory(slug);
    _shell.goTo(ShellController.catalog);
  }

  void _submitSearch(String text) {
    final q = text.trim();
    if (q != books.query.value) books.search(q);
    _shell.goTo(ShellController.catalog);
  }

  void _openSorted(String sort) {
    books.setSort(sort);
    _shell.goTo(ShellController.catalog);
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  List<Book> _digitalBooks() {
    final seen = <int>{};
    return [
      for (final b in [...books.featured, ...books.popular, ...books.latest])
        if (b.hasDigital && seen.add(b.id)) b,
    ];
  }

  void _scrollToDigital() {
    final ctx = _digitalKey.currentContext;
    if (ctx == null) return;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Scrollable.ensureVisible(
      ctx,
      duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: books.loadHome),
        SliverToBoxAdapter(child: _header(context)),
        Obx(() {
          if (books.homeLoading.value) {
            return const SliverToBoxAdapter(child: _HomeSkeleton());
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
          return SliverList.list(children: _content(context));
        }),
      ],
    );
  }

  List<Widget> _content(BuildContext context) {
    final featured = books.featured.toList();
    final hero = featured.isEmpty ? null : featured.first;
    final rest = featured.length > 1 ? featured.sublist(1) : <Book>[];
    final digital = _digitalBooks();
    final popular = books.popular.toList();
    final latest = books.latest.toList();
    return [
      if (hero != null)
        FadeUp(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.margin,
              AppSpace.x2,
              AppSpace.margin,
              0,
            ),
            child: _FeaturedHero(
              book: hero,
              next: featured.length > 1 ? featured[1] : null,
            ),
          ),
        ),
      const SizedBox(height: AppSpace.x2),
      _QuickActions(
        onCatalog: () => _shell.goTo(ShellController.catalog),
        onLoans: () => _shell.goTo(ShellController.loans),
        onDigital: digital.isEmpty ? null : _scrollToDigital,
      ),
      _LoanContext(onTap: () => _shell.goTo(ShellController.loans)),
      if (books.categories.isNotEmpty) ...[
        const SizedBox(height: AppSpace.section),
        const SectionHeader(title: 'Jelajahi kategori'),
        _categories(context),
      ],
      if (rest.isNotEmpty) _Shelf(title: 'Pilihan pustakawan', books: rest),
      if (popular.isNotEmpty)
        _Shelf(
          title: 'Buku populer',
          books: popular,
          onSeeAll: () => _openSorted('popular'),
        ),
      if (latest.isNotEmpty)
        _Shelf(
          title: 'Buku terbaru',
          books: latest,
          onSeeAll: () => _openSorted('newest'),
        ),
      if (digital.isNotEmpty)
        _Shelf(key: _digitalKey, title: 'Bisa dibaca online', books: digital),
      SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom),
    ];
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.margin,
        MediaQuery.paddingOf(context).top + 12,
        AppSpace.margin,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Buku Siap Pinjam',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label(
                    color: context.label,
                  ).copyWith(fontSize: 15),
                ),
              ),
              Obx(
                () => HeaderIconButton(
                  icon: CupertinoIcons.bell,
                  label: 'Notifikasi',
                  badge: notifications.unread.value,
                  onPressed: () => Get.toNamed(Routes.notifications),
                ),
              ),
              const SizedBox(width: 8),
              _AvatarButton(
                auth: auth,
                onTap: () => _shell.goTo(ShellController.account),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _greeting(),
            style: AppText.callout(color: context.labelSecondary),
          ),
          const SizedBox(height: 2),
          Obx(() {
            final name = auth.currentUser.value?.name.trim().split(' ').first;
            return Semantics(
              header: true,
              child: Text(
                'Halo, ${name == null || name.isEmpty ? 'Pembaca' : name}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.title1(color: context.label),
              ),
            );
          }),
          const SizedBox(height: 16),
          SearchBox(
            large: true,
            controller: _search,
            onSubmitted: _submitSearch,
            onClear: () {
              if (books.query.value.isNotEmpty) books.search('');
            },
          ),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context) {
    final list = books.categories;
    return SizedBox(
      height: 46,
      child: Obx(() {
        final selected = books.category.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) => FilterPill(
            label: list[i].name,
            selected: selected == list[i].slug,
            onTap: () => _openCategory(list[i].slug),
          ),
        );
      }),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.auth, required this.onTap});

  final AuthController auth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      semanticLabel: 'Akun',
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Obx(() {
            final name = auth.currentUser.value?.name.trim() ?? '';
            final initial = name.isEmpty
                ? '?'
                : name.characters.first.toUpperCase();
            return DecoratedBox(
              decoration: BoxDecoration(
                color: context.tint,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: Text(
                    initial,
                    style: serifStyle(18, color: context.onTint, height: 1),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// The featured book as the visual anchor of the page: forest panel, large
/// cover with the next featured cover peeking behind it.
class _FeaturedHero extends StatelessWidget {
  const _FeaturedHero({required this.book, this.next});

  final Book book;
  final Book? next;

  static const _ivory = Color(0xFFF6F4ED);
  static const _sageLight = Color(0xFFB9D0BE);

  void _open() => Get.toNamed(Routes.bookDetail, arguments: book);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final coverW = (screenW * 0.34).clamp(104.0, 150.0);
    final coverH = coverW * 1.5;
    final narrow = screenW < 360;
    final text = (book.excerpt ?? book.description ?? '').trim();
    final bg = context.isDark ? context.elevated : AppColors.primary;
    final available = book.isAvailable;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: bg,
        shape: squircle(AppRadius.xl),
        shadows: context.cardShadow,
      ),
      child: Padding(
        padding: EdgeInsets.all(narrow ? 16 : 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            PressableScale(
              onTap: _open,
              semanticLabel: 'Buka ${book.title}',
              child: SizedBox(
                width: coverW + (next != null ? 16 : 0),
                height: coverH + 8,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (next != null)
                      Positioned(
                        left: 16,
                        top: 8,
                        child: Transform.rotate(
                          angle: 0.1,
                          alignment: Alignment.bottomLeft,
                          child: Opacity(
                            opacity: 0.55,
                            child: BookCover(
                              book: next,
                              width: coverW * 0.92,
                              height: coverH * 0.92,
                              outline: true,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      top: 0,
                      child: BookCover(
                        book: book,
                        width: coverW,
                        height: coverH,
                        outline: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: narrow ? 14 : 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    narrow ? 'PILIHAN' : 'PILIHAN PUSTAKAWAN',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.overline(color: _sageLight),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: serifStyle(
                      narrow ? 20 : 24,
                      color: _ivory,
                      height: 1.17,
                    ),
                  ),
                  if (book.author.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      book.author,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.callout(
                        color: _ivory.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                  if (book.rating != null || available != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (book.rating != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                CupertinoIcons.star_fill,
                                size: 13,
                                color: Color(0xFFD9A85E),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                book.rating!.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ivory,
                                  fontFeatures: kTabular,
                                ),
                              ),
                            ],
                          ),
                        if (available != null)
                          StatusBadge(
                            compact: true,
                            color: AppColors.primaryContainer,
                            icon: available
                                ? CupertinoIcons.checkmark_circle_fill
                                : CupertinoIcons.clock,
                            label: available ? 'Tersedia' : 'Dipinjam semua',
                          ),
                      ],
                    ),
                  ],
                  if (text.isNotEmpty && !narrow) ...[
                    const SizedBox(height: 10),
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.callout(
                        color: _ivory.withValues(alpha: 0.78),
                      ).copyWith(fontWeight: FontWeight.w400),
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppButton(
                    label: narrow ? 'Lihat' : 'Lihat buku',
                    icon: CupertinoIcons.arrow_right,
                    style: AppButtonStyle.inverse,
                    compact: true,
                    onPressed: _open,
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

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onCatalog,
    required this.onLoans,
    required this.onDigital,
  });

  final VoidCallback onCatalog;
  final VoidCallback onLoans;
  final VoidCallback? onDigital;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, VoidCallback)>[
      (CupertinoIcons.square_grid_2x2, 'Katalog', onCatalog),
      (CupertinoIcons.heart, 'Favorit', () => Get.toNamed(Routes.favorites)),
      (CupertinoIcons.book, 'Pinjaman', onLoans),
      if (onDigital != null)
        (CupertinoIcons.device_phone_portrait, 'Baca online', onDigital!),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Expanded(
              child: PressableScale(
                semanticLabel: item.$2,
                onTap: item.$3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: context.tintContainer,
                          shape: squircle(AppRadius.lg),
                        ),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: Icon(item.$1, size: 24, color: context.tint),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.$2,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption(
                          color: context.label,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Pinjamanmu" card, only when the member has active loans (real data).
class _LoanContext extends StatelessWidget {
  const _LoanContext({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LoansController>()) return const SizedBox.shrink();
    final loans = Get.find<LoansController>();
    return Obx(() {
      final active = loans.active.toList();
      if (active.isEmpty) return const SizedBox.shrink();
      final overdue = active
          .where((l) => l.status == LoanStatus.overdue || l.isLate)
          .length;
      final due =
          active
              .where(
                (l) =>
                    l.dueAt != null &&
                    (l.status == LoanStatus.borrowed ||
                        l.status == LoanStatus.returnRequested),
              )
              .map((l) => l.dueAt!)
              .toList()
            ..sort();
      final ready = active.where((l) => l.status == LoanStatus.approved).length;
      final String detail;
      var warn = false;
      if (overdue > 0) {
        detail = '$overdue pinjaman terlambat dikembalikan';
        warn = true;
      } else if (due.isNotEmpty) {
        detail = 'Jatuh tempo terdekat ${Helpers.formatDate(due.first)}';
      } else if (ready > 0) {
        detail = '$ready buku siap diambil di perpustakaan';
      } else {
        detail = active.first.statusLabel;
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.margin,
          AppSpace.x2,
          AppSpace.margin,
          0,
        ),
        child: InfoCard(
          onTap: onTap,
          semanticLabel: 'Pinjamanmu',
          child: Row(
            children: [
              SquircleIcon(
                icon: CupertinoIcons.book_fill,
                color: warn ? context.destructive : context.tint,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${active.length} pinjaman aktif',
                      style: AppText.title3(
                        color: context.label,
                      ).copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: AppText.caption(
                        color: warn
                            ? context.destructive
                            : context.labelSecondary,
                      ).copyWith(fontFeatures: kTabular),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 15,
                color: context.labelTertiary,
              ),
            ],
          ),
        ),
      );
    });
  }
}

/// Titled horizontal list of book cards.
class _Shelf extends StatelessWidget {
  const _Shelf({
    super.key,
    required this.title,
    required this.books,
    this.onSeeAll,
  });

  final String title;
  final List<Book> books;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    const cardWidth = 136.0;
    const gap = 14.0;
    final height = BookCard.heightFor(context, cardWidth) + 8;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: title,
            actionLabel: onSeeAll == null ? null : 'Lihat semua',
            onAction: onSeeAll,
          ),
          SizedBox(
            height: height,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const SnapPhysics(itemExtent: cardWidth + gap),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
              clipBehavior: Clip.none,
              itemCount: books.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(right: gap),
                child: BookCard(book: books[i], width: cardWidth),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.margin,
        AppSpace.x2,
        AppSpace.margin,
        0,
      ),
      child: Column(
        children: [
          SkeletonBox(height: 230, radius: AppRadius.xl),
          SizedBox(height: AppSpace.x2),
          Row(
            children: [
              Expanded(child: SkeletonBox(height: 56, radius: AppRadius.lg)),
              SizedBox(width: 12),
              Expanded(child: SkeletonBox(height: 56, radius: AppRadius.lg)),
              SizedBox(width: 12),
              Expanded(child: SkeletonBox(height: 56, radius: AppRadius.lg)),
            ],
          ),
        ],
      ),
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
