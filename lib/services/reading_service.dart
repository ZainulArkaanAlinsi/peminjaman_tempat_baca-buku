import '../models/chapter.dart';
import '../models/json_util.dart';
import 'api_client.dart';

class ReadingService {
  ReadingService(this.api);

  final ApiClient api;

  Future<List<ChapterSummary>> chapters(String slug) async => listOf(
    await api.get('/books/$slug/chapters'),
  ).map(ChapterSummary.fromJson).toList();

  Future<Chapter> chapter(String slug, int position) async => Chapter.fromJson(
    unwrap(await api.get('/books/$slug/chapters/$position')),
  );

  Future<ReadingProgress> progress(String slug) async =>
      ReadingProgress.fromJson(unwrap(await api.get('/books/$slug/progress')));

  Future<void> saveProgress(String slug, int position, int percent) => api.put(
    '/books/$slug/progress',
    body: {'chapter_position': position, 'percent': percent},
  );
}
