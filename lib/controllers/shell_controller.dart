import 'package:get/get.dart';

/// Which bottom tab is visible. Lets any screen jump to another tab.
class ShellController extends GetxController {
  static const home = 0;
  static const catalog = 1;
  static const loans = 2;
  static const account = 3;

  final RxInt tab = home.obs;

  void goTo(int index) => tab.value = index;
}
