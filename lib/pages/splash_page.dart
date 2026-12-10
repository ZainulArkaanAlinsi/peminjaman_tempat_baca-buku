import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../services/api_client.dart' show networkErrorMessage;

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
                if (_offline) ...[
                  Text(
                    networkErrorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: context.labelSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CupertinoButton.filled(
                    borderRadius: BorderRadius.circular(999),
                    onPressed: _navigateNext,
                    child: const Text('Coba lagi'),
                  ),
                ] else
                  const CupertinoActivityIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
