import '../models/app_notification.dart';
import '../models/paged.dart';
import 'api_client.dart';

class NotificationService {
  NotificationService(this.api);

  final ApiClient api;

  Future<Paged<AppNotification>> list({int page = 1}) async => Paged.fromJson(
    await api.get('/notifications', query: {'page': page}),
    AppNotification.fromJson,
  );

  Future<void> markRead(String id) => api.post('/notifications/$id/read');

  Future<void> markAllRead() => api.post('/notifications/read-all');
}
