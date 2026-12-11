import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../services/api_client.dart' show networkErrorMessage;
import '../widgets/app_ui.dart';
import '../widgets/brand.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 700),
    vsync: this,
  )..forward();

  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  bool _offline = false;

  // Ke beranda jika token masih valid, selain itu ke login.
  Future<void> _navigateNext() async {
    if (_offline) setState(() => _offline = false);
    final authController = Get.find<AuthController>();
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 900)),
      authController.restoreSession(),
    ]);
    if (!mounted) return;
    final state = results[1] as SessionState;
    if (state == SessionState.offline) {
      setState(() => _offline = true);
      return;
    }
    Get.offNamed(state == SessionState.signedIn ? Routes.home : Routes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    }
    final curve = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.2, 0.8, 0.2, 1),
    );
    const ivory = Color(0xFFF6F4ED);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curve),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 88, inverse: true),
                  const SizedBox(height: 24),
                  Text(
                    'Buku Siap Pinjam',
                    textAlign: TextAlign.center,
                    style: AppText.display(color: ivory),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Baca kapan saja, di mana saja.',
                    textAlign: TextAlign.center,
                    style: AppText.body(color: ivory.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 40),
                  if (_offline) ...[
                    Text(
                      networkErrorMessage,
                      textAlign: TextAlign.center,
                      style: AppText.body(color: ivory.withValues(alpha: 0.8)),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Coba lagi',
                      style: AppButtonStyle.inverse,
                      expand: false,
                      onPressed: _navigateNext,
                    ),
                  ] else
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: ivory,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
