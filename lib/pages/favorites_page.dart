import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/favorites_controller.dart';
import '../widgets/app_ui.dart';
import '../widgets/book_card.dart';
import '../widgets/state_views.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final FavoritesController controller = Get.find<FavoritesController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: Obx(() {
        if (controller.isLoading.value && controller.items.isEmpty) {
          return const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: GridSkeleton(),
          );
        }
        if (controller.items.isEmpty && controller.error.value.isNotEmpty) {
          return ErrorState(
            message: controller.error.value,
            onRetry: controller.load,
          );
        }
        if (controller.items.isEmpty) {
          return const EmptyState(
            icon: CupertinoIcons.heart,
            title: 'Belum ada favorit',
            message: 'Ketuk ikon hati di halaman buku untuk menyimpannya.',
          );
        }
        final items = controller.items.toList();
        return CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverRefreshControl(onRefresh: controller.load),
            SliverToBoxAdapter(
              child: ScreenHeader(
                title: 'Buku favoritmu',
                subtitle: '${items.length} buku tersimpan',
                safeTop: false,
              ),
            ),
            SliverBookGrid(books: items),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 32 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        );
      }),
    );
  }
}
