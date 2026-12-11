import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../models/app_notification.dart';
import '../utils/helpers.dart';
import '../widgets/app_ui.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/state_views.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationsController controller =
      Get.find<NotificationsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.load());
  }

  void _open(AppNotification n) {
    controller.markRead(n);
    if (n.bookSlug != null && n.bookSlug!.isNotEmpty) {
      Get.toNamed(Routes.bookDetail, arguments: n.bookSlug);
    } else if (n.loanId != null) {
      Get.until((r) => r.settings.name == Routes.home || r.isFirst);
      Get.find<ShellController>().goTo(ShellController.loans);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          Obx(
            () => TextButton(
              onPressed: controller.unread.value > 0
                  ? controller.markAllRead
                  : null,
              child: const Text('Tandai semua'),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.items.isEmpty) {
          return const ListSkeleton(rows: 5);
        }
        if (controller.items.isEmpty && controller.error.value.isNotEmpty) {
          return ErrorState(
            message: controller.error.value,
            onRetry: controller.load,
          );
        }
        if (controller.items.isEmpty) {
          return const EmptyState(
            icon: CupertinoIcons.bell,
            title: 'Belum ada notifikasi',
            message: 'Kabar soal pinjamanmu akan muncul di sini.',
          );
        }
        final items = controller.items.toList();
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 300) controller.loadMore();
            return false;
          },
          child: RefreshIndicator.adaptive(
            onRefresh: controller.load,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppSpace.margin,
                8,
                AppSpace.margin,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _Tile(n: items[i], onTap: _open),
            ),
          ),
        );
      }),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.n, required this.onTap});

  final AppNotification n;
  final void Function(AppNotification) onTap;

  @override
  Widget build(BuildContext context) {
    final icon =
        (n.bookSlug != null && n.bookSlug!.isNotEmpty) || n.loanId != null
        ? CupertinoIcons.book_fill
        : CupertinoIcons.bell_fill;
    return InfoCard(
      onTap: () => onTap(n),
      semanticLabel: n.read ? n.title : 'Belum dibaca, ${n.title}',
      color: n.read
          ? null
          : Color.alphaBlend(
              context.tintContainer.withValues(alpha: 0.55),
              context.surface,
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SquircleIcon(
            icon: icon,
            color: n.read ? context.labelSecondary : context.tint,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        style: AppText.title3(color: context.label).copyWith(
                          fontSize: 15,
                          fontWeight: n.read
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!n.read) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.tint,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 9, height: 9),
                        ),
                      ),
                    ],
                  ],
                ),
                if (n.body.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    n.body,
                    style: AppText.body(
                      color: context.labelSecondary,
                    ).copyWith(fontSize: 14, height: 1.4),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  Helpers.timeAgo(n.createdAt),
                  style: AppText.caption(color: context.labelSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
