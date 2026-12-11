import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/loans_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../widgets/app_ui.dart';
import '../widgets/ios_widgets.dart';

/// Akun tab: profile summary, shortcuts and logout.
class AccountPage extends StatelessWidget {
  AccountPage({super.key});

  final AuthController auth = Get.find<AuthController>();
  final NotificationsController notifications =
      Get.find<NotificationsController>();

  Future<void> _logout() async {
    final ok = await showAppConfirm(
      title: 'Keluar dari akun?',
      message: 'Kamu perlu masuk lagi untuk meminjam dan membaca buku.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (ok) await auth.logout();
  }

  void _openLoans({required bool history}) {
    final loans = Get.find<LoansController>();
    loans.setScope(
      history ? LoansController.scopeHistory : LoansController.scopeActive,
    );
    Get.find<ShellController>().goTo(ShellController.loans);
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        const SliverToBoxAdapter(child: ScreenHeader(title: 'Akun')),
        SliverToBoxAdapter(
          child: Obx(() {
            final user = auth.currentUser.value;
            if (user == null) return const SizedBox.shrink();
            final initial = user.name.trim().isEmpty
                ? '?'
                : user.name.trim().characters.first.toUpperCase();
            final phone = user.phone;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.margin,
                  ),
                  child: InfoCard(
                    padding: const EdgeInsets.all(AppSpace.lg + 2),
                    child: Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.tint,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: Center(
                              child: Text(
                                initial,
                                style: serifStyle(
                                  28,
                                  color: context.onTint,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.title2(color: context.label),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.callout(
                                  color: context.labelSecondary,
                                ),
                              ),
                              if (phone != null && phone.trim().isNotEmpty)
                                Text(
                                  phone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.caption(
                                    color: context.labelSecondary,
                                  ).copyWith(fontFeatures: kTabular),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.x2),
                InsetGroup(
                  header: 'Aktivitas',
                  dividerIndent: 62,
                  children: [
                    GroupRow(
                      title: 'Pinjaman aktif',
                      leading: SquircleIcon(
                        icon: CupertinoIcons.book_fill,
                        color: context.tint,
                      ),
                      onTap: () => _openLoans(history: false),
                    ),
                    GroupRow(
                      title: 'Riwayat pinjaman',
                      leading: SquircleIcon(
                        icon: CupertinoIcons.clock_fill,
                        color: context.tint,
                      ),
                      onTap: () => _openLoans(history: true),
                    ),
                    GroupRow(
                      title: 'Favorit',
                      leading: SquircleIcon(
                        icon: CupertinoIcons.heart_fill,
                        color: context.destructive,
                      ),
                      onTap: () => Get.toNamed(Routes.favorites),
                    ),
                    Obx(
                      () => GroupRow(
                        title: 'Notifikasi',
                        leading: SquircleIcon(
                          icon: CupertinoIcons.bell_fill,
                          color: context.warningText,
                        ),
                        trailing: CountBadge(count: notifications.unread.value),
                        onTap: () => Get.toNamed(Routes.notifications),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.x2),
                InsetGroup(
                  header: 'Pengaturan',
                  dividerIndent: 62,
                  children: [
                    GroupRow(
                      title: 'Edit profil',
                      leading: SquircleIcon(
                        icon: CupertinoIcons.person_fill,
                        color: context.tint,
                      ),
                      onTap: () => Get.toNamed(Routes.editProfile),
                    ),
                    GroupRow(
                      title: 'Keluar',
                      destructive: true,
                      leading: SquircleIcon(
                        icon: CupertinoIcons.square_arrow_right,
                        color: context.destructive,
                      ),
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
