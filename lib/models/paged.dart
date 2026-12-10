import 'json_util.dart';

/// One page of a Laravel paginated collection.
class Paged<T> {
  const Paged({
    required this.items,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total,
    this.unread,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int? total;

  /// Only set by /notifications (meta.unread).
  final int? unread;

  bool get hasMore => currentPage < lastPage;

  factory Paged.fromJson(dynamic json, T Function(Map<String, dynamic>) parse) {
    final meta = json is Map && json['meta'] is Map
        ? json['meta'] as Map
        : const {};
    return Paged(
      items: listOf(json).map(parse).toList(),
      currentPage: asInt(meta['current_page']) ?? 1,
      lastPage: asInt(meta['last_page']) ?? 1,
      total: asInt(meta['total']),
      unread: asInt(meta['unread']),
    );
  }
}
