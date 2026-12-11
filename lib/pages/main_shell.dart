import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../controllers/loans_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../widgets/app_bottom_nav.dart';
import 'account_page.dart';
import 'catalog_page.dart';
import 'home_page.dart';
import 'loans_page.dart';

/// Bottom-tab shell. Refreshes the visible tab on focus and on app resume so
/// changes made on the website or by an admin show up.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  final ShellController _shell = Get.find<ShellController>();
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shell.goTo(ShellController.home);
    _worker = ever<int>(_shell.tab, _refresh);
    _refresh(ShellController.home);
  }

  @override
  void dispose() {
    _worker?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        Get.find<AuthController>().isLoggedIn) {
      _refresh(_shell.tab.value);
    }
  }

  void _refresh(int tab) {
    final books = Get.find<BookController>();
    final notifications = Get.find<NotificationsController>();
    switch (tab) {
      case ShellController.home:
        books.loadHome();
        Get.find<LoansController>().load(LoansController.scopeActive);
        notifications.refreshBadge();
      case ShellController.catalog:
        books.loadBooks();
      case ShellController.loans:
        Get.find<LoansController>().refreshAll();
      case ShellController.account:
        Get.find<AuthController>().refreshUser();
        notifications.refreshBadge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = Get.find<NotificationsController>();
    return Obx(() {
      final index = _shell.tab.value;
      return Scaffold(
        body: IndexedStack(
          index: index,
          children: [HomePage(), CatalogPage(), LoansPage(), AccountPage()],
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: index,
          onTap: _shell.goTo,
          items: appNavItems(accountBadge: notifications.unread.value),
        ),
      );
    });
  }
}
