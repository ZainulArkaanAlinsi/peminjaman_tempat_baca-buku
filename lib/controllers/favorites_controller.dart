import 'package:get/get.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import '../utils/helpers.dart';

class FavoritesController extends GetxController {
  FavoritesController({BookService? service})
    : _service = service ?? Get.find<BookService>();

  final BookService _service;

  final RxList<Book> items = <Book>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Future<void> load() async {
    isLoading.value = items.isEmpty;
    try {
      items.assignAll((await _service.favorites()).items);
      error.value = '';
    } catch (e) {
      error.value = Helpers.errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Calls the API; throws on failure so callers can revert optimistic UI.
  Future<void> setFavorite(Book book, bool value) async {
    if (value) {
      await _service.addFavorite(book.id);
      if (!items.any((b) => b.id == book.id)) {
        items.insert(0, book.copyWith(isFavorite: true));
      }
    } else {
      await _service.removeFavorite(book.slug);
      items.removeWhere((b) => b.id == book.id);
    }
  }

  void reset() => items.clear();
}
