import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/brand.dart';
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
      appBar: AppBar(title: const Text('Buat akun')),
      body: AutofillGroup(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            top: 12,
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            const Center(child: BrandMark(size: 56)),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Isi data diri untuk mulai meminjam dan membaca buku.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: context.labelSecondary),
              ),
            ),
            const SizedBox(height: 24),
            InsetGroup(
              header: 'Profil',
              children: [
                GroupTextField(
                  controller: nameController,
                  placeholder: 'Nama lengkap',
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                ),
                GroupTextField(
                  controller: emailController,
                  placeholder: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
              ],
            ),
            const SizedBox(height: 28),
            Obx(
              () => InsetGroup(
                header: 'Kata sandi',
                footer: 'Minimal 8 karakter.',
                children: [
                  GroupTextField(
                    controller: passwordController,
                    placeholder: 'Kata sandi',
                    obscure: obscurePassword.value,
                    onToggleObscure: obscurePassword.toggle,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                  GroupTextField(
                    controller: confirmPasswordController,
                    placeholder: 'Ulangi kata sandi',
                    obscure: obscureConfirmPassword.value,
                    onToggleObscure: obscureConfirmPassword.toggle,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Dengan mendaftar, kamu menyetujui '),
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
                style: TextStyle(fontSize: 13, color: context.labelSecondary),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: authController.isLoading.value ? null : _submit,
                    child: authController.isLoading.value
                        ? const CupertinoActivityIndicator()
                        : const Text('Daftar'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Sudah punya akun?',
                  style: TextStyle(fontSize: 15, color: context.labelSecondary),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(44, 44),
                  onPressed: () => Get.offNamed(Routes.login),
                  child: Text(
                    'Masuk',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.tint,
                    ),
                  ),
                ),
              ],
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
