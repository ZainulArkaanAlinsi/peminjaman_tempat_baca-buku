import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/notifications_controller.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/state_views.dart';

/// Akun tab: profile summary, shortcuts and logout.
class AccountPage extends StatelessWidget {
  AccountPage({super.key});

  final AuthController auth = Get.find<AuthController>();
  final NotificationsController notifications =
      Get.find<NotificationsController>();

  Future<void> _logout() async {
    final ok = await showIosConfirm(
      title: 'Keluar dari akun?',
      message: 'Kamu perlu masuk lagi untuk meminjam dan membaca buku.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (ok) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        largeNavBar(context, 'Akun'),
        SliverToBoxAdapter(
          child: Obx(() {
            final user = auth.currentUser.value;
            if (user == null) return const SizedBox.shrink();
            final initial = user.name.isEmpty
                ? '?'
                : user.name.characters.first.toUpperCase();
            return Column(
              children: [
                const SizedBox(height: 8),
                InsetGroup(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: context.tint.withValues(
                              alpha: 0.15,
                            ),
                            child: Text(
                              initial,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: context.tint,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: context.labelSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                InsetGroup(
                  dividerIndent: 60,
                  children: [
                    GroupRow(
                      title: 'Edit profil',
                      leading: const SquircleIcon(
                        icon: CupertinoIcons.person_fill,
                        color: AppColors.blue,
                      ),
                      onTap: () => Get.toNamed(Routes.editProfile),
                    ),
                    GroupRow(
                      title: 'Favorit',
                      leading: const SquircleIcon(
                        icon: CupertinoIcons.heart_fill,
                        color: AppColors.pink,
                      ),
                      onTap: () => Get.toNamed(Routes.favorites),
                    ),
                    Obx(
                      () => GroupRow(
                        title: 'Notifikasi',
                        leading: const SquircleIcon(
                          icon: CupertinoIcons.bell_fill,
                          color: AppColors.orange,
                        ),
                        trailing: CountBadge(count: notifications.unread.value),
                        onTap: () => Get.toNamed(Routes.notifications),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                InsetGroup(
                  children: [
                    GroupRow(
                      title: 'Keluar',
                      destructive: true,
                      onTap: _logout,
                    ),
                  ],
                ),
                SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom),
              ],
            );
          }),
        ),
      ],
    );
  }
}
