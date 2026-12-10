import 'package:get/get.dart';
import '../models/book.dart';
import '../pages/book_detail_page.dart';
import '../pages/edit_profile_page.dart';
import '../pages/favorites_page.dart';
import '../pages/login_page.dart';
import '../pages/main_shell.dart';
import '../pages/notifications_page.dart';
import '../pages/reader_page.dart';
import '../pages/register_page.dart';
import '../pages/splash_page.dart';

class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const bookDetail = '/book-detail';
  static const reader = '/reader';
  static const favorites = '/favorites';
  static const notifications = '/notifications';
  static const editProfile = '/edit-profile';
}

class AppPages {
  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashPage(),
      transition: Transition.fade,
    ),
    GetPage(
      name: Routes.login,
      page: () => LoginPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.register,
      page: () => RegisterPage(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.home,
      page: () => const MainShell(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.bookDetail,
      page: () {
        // Arguments: Book, or a slug String.
        final args = Get.arguments;
        if (args is Book) return BookDetailPage(slug: args.slug, initial: args);
        if (args is String) return BookDetailPage(slug: args);
        return const SplashPage();
      },
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.reader,
      page: () {
        final args = Get.arguments;
        if (args is Book) return ReaderPage(book: args);
        return const SplashPage();
      },
      transition: Transition.downToUp,
    ),
    GetPage(
      name: Routes.favorites,
      page: () => const FavoritesPage(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.notifications,
      page: () => const NotificationsPage(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: Routes.editProfile,
      page: () => EditProfilePage(),
      transition: Transition.cupertino,
    ),
  ];
}
