import 'package:get/get.dart';

import '../app/routes.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../utils/helpers.dart';
import '../widgets/ios_widgets.dart';
import 'book_controller.dart';
import 'favorites_controller.dart';
import 'loans_controller.dart';
import 'notifications_controller.dart';

enum SessionState { signedIn, signedOut, offline }

class AuthController extends GetxController {
  AuthController({AuthService? service, ApiClient? api})
    : _service = service ?? Get.find<AuthService>(),
      _api = api ?? Get.find<ApiClient>();

  final AuthService _service;
  final ApiClient _api;

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = _onSessionExpired;
  }

  bool get isLoggedIn => currentUser.value != null;

  /// Checks the stored token against /auth/me.
  Future<SessionState> restoreSession() async {
    await _api.loadToken();
    if (!_api.hasToken) return SessionState.signedOut;
    try {
      currentUser.value = await _service.me();
      return SessionState.signedIn;
    } on ApiException catch (e) {
      if (e.isNetwork || e.status >= 500) return SessionState.offline;
      await _api.clearToken();
      return SessionState.signedOut;
    }
  }

  /// Returns true on success. Errors are shown as a toast.
  Future<bool> login(String email, String password) =>
      _authenticate(() => _service.login(email, password));

  Future<bool> register(
    String name,
    String email,
    String password,
    String confirmation,
  ) => _authenticate(
    () => _service.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: confirmation,
    ),
  );

  Future<bool> _authenticate(Future<User> Function() action) async {
    isLoading.value = true;
    try {
      currentUser.value = await action();
      return true;
    } catch (e) {
      AppToast.show(Helpers.errorText(e), isError: true);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async {
    isLoading.value = true;
    try {
      currentUser.value = await _service.updateProfile(
        name: name,
        email: email,
        phone: phone,
      );
      AppToast.show('Profil diperbarui.');
      return true;
    } catch (e) {
      AppToast.show(Helpers.errorText(e), isError: true);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Re-reads the user (e.g. on app resume). Silent on failure.
  Future<void> refreshUser() async {
    if (!isLoggedIn) return;
    try {
      currentUser.value = await _service.me();
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {
      await _api.clearToken();
    }
    _resetSession();
    Get.offAllNamed(Routes.login);
  }

  void _onSessionExpired() {
    if (!isLoggedIn) return;
    _resetSession();
    Get.offAllNamed(Routes.login);
    AppToast.show('Sesi berakhir. Silakan masuk lagi.', isError: true);
  }

  void _resetSession() {
    currentUser.value = null;
    if (Get.isRegistered<LoansController>()) {
      Get.find<LoansController>().reset();
    }
    if (Get.isRegistered<FavoritesController>()) {
      Get.find<FavoritesController>().reset();
    }
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().reset();
    }
    if (Get.isRegistered<BookController>()) Get.find<BookController>().reset();
  }
}
