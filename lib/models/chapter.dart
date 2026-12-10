import 'json_util.dart';

class ChapterSummary {
  const ChapterSummary({required this.position, required this.title});

  final int position;
  final String title;

  factory ChapterSummary.fromJson(Map<String, dynamic> json) => ChapterSummary(
    position: asInt(json['position']) ?? 1,
    title: '${json['title'] ?? ''}',
  );
}

class Chapter {
  const Chapter({
    required this.position,
    required this.title,
    required this.body,
    required this.total,
  });

  final int position;
  final String title;

  /// Simple HTML (`<p>` paragraphs).
  final String body;
  final int total;

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
    position: asInt(json['position']) ?? 1,
    title: '${json['title'] ?? ''}',
    body: '${json['body'] ?? ''}',
    total: asInt(json['total']) ?? 1,
  );
}

class ReadingProgress {
  const ReadingProgress({this.chapterPosition = 1, this.percent = 0});

  final int chapterPosition;
  final int percent;

  factory ReadingProgress.fromJson(Map<String, dynamic> json) =>
      ReadingProgress(
        chapterPosition: asInt(json['chapter_position']) ?? 1,
        percent: asInt(json['percent']) ?? 0,
      );
}
