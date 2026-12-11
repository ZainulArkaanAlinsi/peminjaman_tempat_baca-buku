import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_ui.dart';
import 'login_page.dart' show AuthHeader;
import '../widgets/ios_widgets.dart';

class RegisterPage extends StatelessWidget {
  RegisterPage({super.key});

  final AuthController authController = Get.find<AuthController>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  Future<void> _submit() async {
    if (!_validateForm()) return;
    final ok = await authController.register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
      confirmPasswordController.text,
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
              title: 'Buat akun',
              subtitle: 'Isi data diri untuk mulai meminjam dan membaca buku.',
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
                    controller: nameController,
                    label: 'Nama lengkap',
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: AppSpace.lg),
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
                      hint: 'Minimal 8 karakter',
                      obscure: obscurePassword.value,
                      onToggleObscure: obscurePassword.toggle,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Obx(
                    () => AppTextField(
                      controller: confirmPasswordController,
                      label: 'Ulangi kata sandi',
                      obscure: obscureConfirmPassword.value,
                      onToggleObscure: obscureConfirmPassword.toggle,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Dengan mendaftar, kamu menyetujui ',
                        ),
                        TextSpan(
                          text: 'Syarat & Ketentuan',
                          style: TextStyle(color: context.tint),
                        ),
                        const TextSpan(text: ' dan '),
                        TextSpan(
                          text: 'Kebijakan Privasi',
                          style: TextStyle(color: context.tint),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    style: AppText.caption(color: context.labelSecondary),
                  ),
                  const SizedBox(height: AppSpace.x2),
                  Obx(
                    () => AppButton(
                      label: 'Daftar',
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
                        'Sudah punya akun?',
                        style: AppText.callout(color: context.labelSecondary),
                      ),
                      TextButton(
                        onPressed: () => Get.offNamed(Routes.login),
                        child: const Text('Masuk'),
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

  bool _validateForm() {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      AppToast.show('Lengkapi semua kolom dulu.', isError: true);
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      AppToast.show('Kedua kata sandi belum sama.', isError: true);
      return false;
    }

    if (passwordController.text.length < 8) {
      AppToast.show('Kata sandi minimal 8 karakter.', isError: true);
      return false;
    }

    return true;
  }
}
