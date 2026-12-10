import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/ios_widgets.dart';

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
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 48, bottom: 24),
            children: [
              Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: context.tint,
                    shape: squircle(22),
                  ),
                  child: const SizedBox(
                    width: 84,
                    height: 84,
                    child: Icon(
                      CupertinoIcons.book_fill,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Masuk',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Lanjutkan bacaanmu di Buku Siap Pinjam.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: context.labelSecondary),
              ),
              const SizedBox(height: 32),
              InsetGroup(
                children: [
                  GroupTextField(
                    controller: emailController,
                    placeholder: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  Obx(
                    () => GroupTextField(
                      controller: passwordController,
                      placeholder: 'Kata sandi',
                      obscure: obscurePassword.value,
                      onToggleObscure: obscurePassword.toggle,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(44, 44),
                    onPressed: () => AppToast.show(
                      'Atur ulang kata sandi akan hadir di versi berikutnya.',
                    ),
                    child: Text(
                      'Lupa kata sandi?',
                      style: TextStyle(fontSize: 15, color: context.tint),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Obx(
                  () => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authController.isLoading.value
                          ? null
                          : _submit,
                      child: authController.isLoading.value
                          ? const CupertinoActivityIndicator()
                          : const Text('Masuk'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Belum punya akun?',
                    style: TextStyle(
                      fontSize: 15,
                      color: context.labelSecondary,
                    ),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(44, 44),
                    onPressed: () => Get.toNamed(Routes.register),
                    child: Text(
                      'Daftar',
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
      ),
    );
  }
}
