import 'package:get/get.dart';

import '../models/app_notification.dart';
import '../services/notification_service.dart';
import '../utils/helpers.dart';
import '../widgets/ios_widgets.dart';

class NotificationsController extends GetxController {
  NotificationsController({NotificationService? service})
    : _service = service ?? Get.find<NotificationService>();

  final NotificationService _service;

  final RxList<AppNotification> items = <AppNotification>[].obs;
  final RxInt unread = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;

  int _page = 1;
  bool _hasMore = false;
  bool get hasMore => _hasMore;

  Future<void> load() async {
    isLoading.value = items.isEmpty;
    try {
      final page = await _service.list();
      items.assignAll(page.items);
      unread.value = page.unread ?? items.where((n) => !n.read).length;
      _page = 1;
      _hasMore = page.hasMore;
      error.value = '';
    } catch (e) {
      error.value = Helpers.errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Quietly updates the unread badge (tab focus / resume).
  Future<void> refreshBadge() async {
    try {
      final page = await _service.list();
      unread.value = page.unread ?? unread.value;
      if (items.isNotEmpty) {
        items.assignAll(page.items);
        _page = 1;
        _hasMore = page.hasMore;
      }
    } catch (_) {}
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final page = await _service.list(page: _page + 1);
      items.addAll(page.items);
      _page += 1;
      _hasMore = page.hasMore;
    } catch (_) {
      _hasMore = false;
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> markRead(AppNotification n) async {
    if (n.read) return;
    final index = items.indexWhere((e) => e.id == n.id);
    if (index < 0) return;
    items[index] = n.asRead();
    if (unread.value > 0) unread.value -= 1;
    try {
      await _service.markRead(n.id);
    } catch (e) {
      items[index] = n;
      unread.value += 1;
      AppToast.show(Helpers.errorText(e), isError: true);
    }
  }

  Future<void> markAllRead() async {
    final before = List<AppNotification>.of(items);
    final beforeUnread = unread.value;
    items.assignAll(items.map((n) => n.asRead()));
    unread.value = 0;
    try {
      await _service.markAllRead();
    } catch (e) {
      items.assignAll(before);
      unread.value = beforeUnread;
      AppToast.show(Helpers.errorText(e), isError: true);
    }
  }

  void reset() {
    items.clear();
    unread.value = 0;
  }
}
