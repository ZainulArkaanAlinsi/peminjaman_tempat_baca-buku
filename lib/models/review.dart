import 'json_util.dart';

class Review {
  const Review({
    required this.id,
    required this.rating,
    this.body,
    this.author,
    this.isMine = false,
    this.createdAt,
  });

  final int id;
  final int rating;
  final String? body;
  final String? author;
  final bool isMine;
  final DateTime? createdAt;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: asInt(json['id']) ?? 0,
    rating: asInt(json['rating']) ?? 0,
    body: json['body'] as String?,
    author: json['author'] as String?,
    isMine: json['is_mine'] == true,
    createdAt: asDate(json['created_at']),
  );

  Review copyWith({bool? isMine}) => Review(
    id: id,
    rating: rating,
    body: body,
    author: author,
    isMine: isMine ?? this.isMine,
    createdAt: createdAt,
  );
}
