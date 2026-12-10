import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/book_controller.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/loans_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/shell_controller.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import '../services/loan_service.dart';
import '../services/notification_service.dart';
import '../services/reading_service.dart';

/// Registers the API client, services and app-wide controllers.
void registerDependencies() {
  final api = Get.put(ApiClient(), permanent: true);
  Get.put(AuthService(api), permanent: true);
  Get.put(BookService(api), permanent: true);
  Get.put(LoanService(api), permanent: true);
  Get.put(NotificationService(api), permanent: true);
  Get.put(ReadingService(api), permanent: true);

  Get.put(ShellController(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(BookController(), permanent: true);
  Get.put(LoansController(), permanent: true);
  Get.put(FavoritesController(), permanent: true);
  Get.put(NotificationsController(), permanent: true);
}
