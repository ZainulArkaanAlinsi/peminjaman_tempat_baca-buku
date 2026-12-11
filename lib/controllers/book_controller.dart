import 'dart:async';

import 'package:get/get.dart';

import '../models/book.dart';
import '../models/paged.dart';
import '../services/book_service.dart';
import '../utils/helpers.dart';

/// Home sections (featured/popular/categories) and the searchable catalogue.
class BookController extends GetxController {
  BookController({BookService? service})
    : _service = service ?? Get.find<BookService>();

  final BookService _service;

  // Home
  final RxList<Book> featured = <Book>[].obs;
  final RxList<Book> popular = <Book>[].obs;
  final RxList<Book> latest = <Book>[].obs;
  final RxList<Category> categories = <Category>[].obs;
  final RxBool homeLoading = false.obs;
  final RxString homeError = ''.obs;

  // Catalogue
  final RxList<Book> books = <Book>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;
  final RxString query = ''.obs;

  /// Total matches reported by the API for the current filters.
  final RxnInt total = RxnInt();

  /// Category slug; empty means all.
  final RxString category = ''.obs;
  final RxBool onlyAvailable = false.obs;

  /// One of newest, popular, rating, title.
  final RxString sort = 'newest'.obs;

  int _page = 1;
  bool _hasMore = false;
  int _generation = 0;
  Timer? _debounce;

  bool get hasMore => _hasMore;

  Future<void> loadHome() async {
    homeLoading.value = featured.isEmpty && popular.isEmpty;
    try {
      final results = await Future.wait([
        _service.featured(),
        _service.popular(),
        _service.categories(),
      ]);
      featured.assignAll(results[0] as List<Book>);
      popular.assignAll(results[1] as List<Book>);
      categories.assignAll(results[2] as List<Category>);
      // The newest shelf is optional: a failure here must not hide the rest.
      try {
        final page = await _service.list(sort: 'newest', perPage: 12);
        latest.assignAll(page.items);
      } catch (_) {}
      homeError.value = '';
    } catch (e) {
      homeError.value = Helpers.errorText(e);
    } finally {
      homeLoading.value = false;
    }
  }

  /// Loads page 1 with the current filters (pull-to-refresh, filter change).
  Future<void> loadBooks() async {
    final gen = ++_generation;
    isLoading.value = books.isEmpty;
    try {
      final page = await _fetch(1);
      if (gen != _generation) return;
      books.assignAll(page.items);
      total.value = page.total;
      _page = 1;
      _hasMore = page.hasMore;
      error.value = '';
    } catch (e) {
      if (gen != _generation) return;
      error.value = Helpers.errorText(e);
    } finally {
      if (gen == _generation) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || isLoadingMore.value || isLoading.value) return;
    final gen = _generation;
    isLoadingMore.value = true;
    try {
      final page = await _fetch(_page + 1);
      if (gen != _generation) return;
      books.addAll(page.items);
      _page += 1;
      _hasMore = page.hasMore;
    } catch (e) {
      if (gen == _generation) {
        error.value = '';
        _hasMore = false;
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<Paged<Book>> _fetch(int page) => _service.list(
    page: page,
    query: query.value,
    category: category.value,
    available: onlyAvailable.value,
    sort: sort.value,
  );

  void search(String text) {
    query.value = text;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      books.clear();
      loadBooks();
    });
  }

  void setCategory(String slug) {
    category.value = slug;
    books.clear();
    loadBooks();
  }

  void setAvailable(bool value) {
    onlyAvailable.value = value;
    books.clear();
    loadBooks();
  }

  void setSort(String value) {
    sort.value = value;
    books.clear();
    loadBooks();
  }

  void resetFilters() {
    query.value = '';
    category.value = '';
    onlyAvailable.value = false;
    sort.value = 'newest';
    books.clear();
    loadBooks();
  }

  bool get isFiltered =>
      query.value.isNotEmpty ||
      category.value.isNotEmpty ||
      onlyAvailable.value;

  /// Clears per-user data (favorite flags) on logout.
  void reset() {
    featured.clear();
    popular.clear();
    latest.clear();
    books.clear();
    _hasMore = false;
    _generation++;
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
