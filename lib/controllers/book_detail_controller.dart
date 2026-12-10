import 'package:get/get.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../models/review.dart';
import '../services/api_client.dart';
import '../services/book_service.dart';
import '../utils/helpers.dart';
import '../widgets/ios_widgets.dart';
import 'auth_controller.dart';
import 'favorites_controller.dart';
import 'loans_controller.dart';

/// State of one book detail screen (created per screen, tagged by slug).
class BookDetailController extends GetxController {
  BookDetailController(
    this.slug, {
    Book? initial,
    BookService? service,
    LoansController? loans,
    FavoritesController? favorites,
  }) : book = Rx<Book?>(initial),
       _service = service ?? Get.find<BookService>(),
       _loans = loans ?? Get.find<LoansController>(),
       _favorites = favorites ?? Get.find<FavoritesController>();

  final String slug;
  final BookService _service;
  final LoansController _loans;
  final FavoritesController _favorites;

  final Rx<Book?> book;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxList<Review> reviews = <Review>[].obs;
  final RxBool isBorrowing = false.obs;
  final RxBool isFavoriteBusy = false.obs;

  static const rulesText =
      'Permintaan pinjam akan diperiksa petugas perpustakaan. Setelah '
      'disetujui, ambil bukumu di perpustakaan sebelum batas waktu '
      'pengambilan, dan kembalikan sebelum jatuh tempo. Keterlambatan dapat '
      'memengaruhi pinjamanmu berikutnya.';

  /// The member's current loan for this book (any non-final status).
  Loan? get activeLoan {
    final b = book.value;
    return b == null ? null : _loans.activeLoanFor(b.id);
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() async {
    isLoading.value = book.value == null;
    try {
      final results = await Future.wait([
        _service.show(slug),
        _service.reviews(slug).then<Object>((p) => p.items),
        _loans.load(LoansController.scopeActive).then<Object>((_) => 0),
      ]);
      book.value = results[0] as Book;
      _setReviews(results[1] as List<Review>);
      error.value = '';
    } catch (e) {
      // Keep whatever we already show; surface the error only when empty.
      if (book.value == null) error.value = Helpers.errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  void _setReviews(List<Review> list) {
    final name = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentUser.value?.name
        : null;
    // The public reviews endpoint is not authenticated, so is_mine can be
    // false; fall back to matching the author name.
    reviews.assignAll(
      list.map(
        (r) => !r.isMine && name != null && r.author == name
            ? r.copyWith(isMine: true)
            : r,
      ),
    );
  }

  Review? get myReview => reviews.firstWhereOrNull((r) => r.isMine);

  /// Optimistic favorite toggle; reverts and toasts on failure.
  Future<void> toggleFavorite() async {
    final current = book.value;
    if (current == null || isFavoriteBusy.value) return;
    final target = !current.isFavorite;
    isFavoriteBusy.value = true;
    book.value = current.copyWith(isFavorite: target);
    try {
      await _favorites.setFavorite(current, target);
    } catch (e) {
      book.value = current;
      AppToast.show(Helpers.errorText(e), isError: true);
    } finally {
      isFavoriteBusy.value = false;
    }
  }

  /// Sends the loan request (caller already confirmed).
  Future<bool> borrow() async {
    final b = book.value;
    if (b == null || isBorrowing.value) return false;
    isBorrowing.value = true;
    try {
      await _loans.request(b.id);
      AppToast.show('Permintaan pinjam terkirim. Tunggu persetujuan petugas.');
      await load();
      return true;
    } on ApiException catch (e) {
      AppToast.show(e.displayMessage, isError: true);
      return false;
    } catch (e) {
      AppToast.show(Helpers.errorText(e), isError: true);
      return false;
    } finally {
      isBorrowing.value = false;
    }
  }

  Future<bool> saveReview(int rating, String? body) async {
    try {
      final existing = myReview;
      final text = body?.trim().isEmpty ?? true ? null : body!.trim();
      final saved = existing == null
          ? await _service.createReview(slug, rating, text)
          : await _service.updateReview(existing.id, rating, text);
      final mine = saved.copyWith(isMine: true);
      final index = reviews.indexWhere((r) => r.id == mine.id);
      if (index >= 0) {
        reviews[index] = mine;
      } else {
        reviews.insert(0, mine);
      }
      AppToast.show('Ulasan tersimpan.');
      // Refresh the average rating shown on the book.
      _service
          .show(slug)
          .then<void>((b) => book.value = b, onError: (Object _) {});
      return true;
    } catch (e) {
      AppToast.show(Helpers.errorText(e), isError: true);
      return false;
    }
  }
}
