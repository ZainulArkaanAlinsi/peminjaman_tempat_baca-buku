import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../models/app_notification.dart';
import '../utils/helpers.dart';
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
            () => CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size(44, 44),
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
          return const Center(child: CupertinoActivityIndicator(radius: 14));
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
              padding: EdgeInsets.only(
                top: 8,
                bottom: 24 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 0.5, indent: 36, color: context.separator),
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
    return InkWell(
      onTap: () => onTap(n),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 20,
                child: n.read
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.tint,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox(width: 10, height: 10),
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: n.read ? FontWeight.w400 : FontWeight.w600,
                        color: context.label,
                      ),
                    ),
                    if (n.body.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.labelSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      Helpers.timeAgo(n.createdAt),
                      style: TextStyle(
                        fontSize: 13,
                        color: context.labelSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
