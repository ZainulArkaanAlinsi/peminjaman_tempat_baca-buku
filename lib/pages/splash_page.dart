import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';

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

  // Ke home jika sesi tersimpan, selain itu ke login
  Future<void> _navigateNext() async {
    final authController = Get.find<AuthController>();
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 1200)),
      authController.checkAuthStatus(),
    ]);
    if (!mounted) return;
    Get.offNamed(
      authController.currentUser.value != null ? Routes.home : Routes.login,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return Scaffold(
      backgroundColor: context.surface,
      body: Center(
        child: FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curve),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: context.tint,
                    shape: squircle(26),
                  ),
                  child: const SizedBox(
                    width: 100,
                    height: 100,
                    child: Icon(
                      CupertinoIcons.book_fill,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Buku Siap Pinjam',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Baca kapan saja, di mana saja.',
                  style: TextStyle(fontSize: 15, color: context.labelSecondary),
                ),
                const SizedBox(height: 40),
                const CupertinoActivityIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
