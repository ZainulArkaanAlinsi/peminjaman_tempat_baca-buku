import 'json_util.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.event,
    this.loanId,
    this.bookSlug,
    this.read = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String? event;
  final int? loanId;
  final String? bookSlug;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        body: '${json['body'] ?? ''}',
        event: json['event'] as String?,
        loanId: asInt(json['loan_id']),
        bookSlug: json['book_slug'] as String?,
        read: json['read'] == true,
        createdAt: asDate(json['created_at']),
      );

  AppNotification asRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    event: event,
    loanId: loanId,
    bookSlug: bookSlug,
    read: true,
    createdAt: createdAt,
  );
}
