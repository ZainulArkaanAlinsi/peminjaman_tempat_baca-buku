import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/ios_widgets.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Obx(() {
        final user = authController.currentUser.value;

        if (user == null) {
          return Center(
            child: Text(
              'Kamu belum masuk.',
              style: TextStyle(fontSize: 17, color: context.labelSecondary),
            ),
          );
        }

        final initial = user.name.isEmpty
            ? '?'
            : user.name.characters.first.toUpperCase();

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            top: 12,
            bottom: 32 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            // Account card
            InsetGroup(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: context.tint.withValues(alpha: 0.15),
                        foregroundImage: user.photoUrl != null
                            ? NetworkImage(user.photoUrl!)
                            : null,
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
                              style: Theme.of(context).textTheme.headlineSmall,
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
              header: 'Aktivitas',
              dividerIndent: 57,
              children: [
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.book_fill,
                    color: AppColors.blue,
                  ),
                  title: 'Sudah dibaca',
                  trailing: _Count(user.readingHistory.length),
                ),
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.heart_fill,
                    color: AppColors.pink,
                  ),
                  title: 'Favorit',
                  trailing: _Count(user.favorites.length),
                ),
              ],
            ),
            const SizedBox(height: 28),

            InsetGroup(
              header: 'Pengaturan',
              dividerIndent: 57,
              children: [
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.person_fill,
                    color: AppColors.gray,
                  ),
                  title: 'Edit profil',
                  onTap: () => _comingSoon('Edit profil'),
                ),
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.bell_fill,
                    color: AppColors.red,
                  ),
                  title: 'Notifikasi',
                  onTap: () => _comingSoon('Notifikasi'),
                ),
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.lock_fill,
                    color: AppColors.blue,
                  ),
                  title: 'Privasi & keamanan',
                  onTap: () => _comingSoon('Privasi & keamanan'),
                ),
                GroupRow(
                  leading: const SquircleIcon(
                    icon: CupertinoIcons.info,
                    color: AppColors.tint,
                  ),
                  title: 'Tentang aplikasi',
                  onTap: _showAbout,
                ),
              ],
            ),
            const SizedBox(height: 28),

            InsetGroup(
              children: [
                GroupRow(
                  title: 'Keluar',
                  destructive: true,
                  onTap: () async {
                    final ok = await showIosConfirm(
                      title: 'Keluar dari akun?',
                      message:
                          'Kamu perlu masuk lagi untuk membaca dan menyimpan favorit.',
                      confirmLabel: 'Keluar',
                      destructive: true,
                    );
                    if (ok) authController.logout();
                  },
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  void _comingSoon(String feature) {
    AppToast.show('$feature akan hadir di versi berikutnya.');
  }

  void _showAbout() {
    showCupertinoDialog<void>(
      context: Get.context!,
      barrierDismissible: true,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Buku Siap Pinjam'),
        content: const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Versi 1.0.0\nBaca ratusan buku dari berbagai kategori, kapan saja.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value);

  final int value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$value',
      style: TextStyle(
        fontSize: 17,
        color: context.labelSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
