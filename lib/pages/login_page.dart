import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_ui.dart';
import '../widgets/brand.dart';
import '../widgets/ios_widgets.dart';

/// Forest brand panel on top, form below.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpace.margin + 4,
          MediaQuery.paddingOf(context).top + 28,
          AppSpace.margin + 4,
          32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  IconButton(
                    tooltip: 'Kembali',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () => Get.back<void>(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: Color(0xFFF6F4ED),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                const BrandMark(size: 40, inverse: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Buku Siap Pinjam',
                    style: AppText.label(
                      color: const Color(0xFFF6F4ED),
                    ).copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Semantics(
              header: true,
              child: Text(
                title,
                style: AppText.display(color: const Color(0xFFF6F4ED)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: AppText.body(
                color: const Color(0xFFF6F4ED).withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final AuthController authController = Get.find<AuthController>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final RxBool obscurePassword = true.obs;

  Future<void> _submit() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      AppToast.show('Isi email dan kata sandi dulu.', isError: true);
      return;
    }
    final ok = await authController.login(
      emailController.text.trim(),
      passwordController.text,
    );
    if (ok) Get.offAllNamed(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AutofillGroup(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            const AuthHeader(
              title: 'Masuk',
              subtitle: 'Lanjutkan bacaanmu di Buku Siap Pinjam.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.margin,
                AppSpace.x2,
                AppSpace.margin,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Obx(
                    () => AppTextField(
                      controller: passwordController,
                      label: 'Kata sandi',
                      obscure: obscurePassword.value,
                      onToggleObscure: obscurePassword.toggle,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(height: AppSpace.x2),
                  Obx(
                    () => AppButton(
                      label: 'Masuk',
                      loading: authController.isLoading.value,
                      onPressed: _submit,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun?',
                        style: AppText.callout(color: context.labelSecondary),
                      ),
                      TextButton(
                        onPressed: () => Get.toNamed(Routes.register),
                        child: const Text('Daftar'),
                      ),
                    ],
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
