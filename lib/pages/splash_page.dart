import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../controllers/auth_controller.dart';
import '../services/api_client.dart' show networkErrorMessage;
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
      curve: Curves.easeOutCubic,
    );
    return Scaffold(
      backgroundColor: context.groupedBg,
      body: Center(
        child: FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(curve),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 100),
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
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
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
