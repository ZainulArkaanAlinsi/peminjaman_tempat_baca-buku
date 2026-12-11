import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../utils/helpers.dart';
import '../app/theme.dart';
import '../widgets/app_ui.dart';
import '../widgets/ios_widgets.dart';

class EditProfilePage extends StatelessWidget {
  EditProfilePage({super.key});

  final AuthController auth = Get.find<AuthController>();
  late final TextEditingController name = TextEditingController(
    text: auth.currentUser.value?.name,
  );
  late final TextEditingController email = TextEditingController(
    text: auth.currentUser.value?.email,
  );
  late final TextEditingController phone = TextEditingController(
    text: auth.currentUser.value?.phone,
  );

  Future<void> _save() async {
    if (name.text.trim().isEmpty || !Helpers.isValidEmail(email.text.trim())) {
      AppToast.show('Isi nama dan email yang valid.', isError: true);
      return;
    }
    final ok = await auth.updateProfile(
      name: name.text.trim(),
      email: email.text.trim(),
      phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
    );
    if (ok) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profil')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          AppSpace.margin,
          8,
          AppSpace.margin,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          AppTextField(
            controller: name,
            label: 'Nama lengkap',
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: AppSpace.lg),
          AppTextField(
            controller: email,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: AppSpace.lg),
          AppTextField(
            controller: phone,
            label: 'Nomor telepon (opsional)',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpace.x2),
          Obx(
            () => AppButton(
              label: 'Simpan',
              loading: auth.isLoading.value,
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}
