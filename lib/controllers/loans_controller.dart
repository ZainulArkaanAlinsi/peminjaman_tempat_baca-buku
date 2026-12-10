import 'package:get/get.dart';

import '../models/loan.dart';
import '../services/loan_service.dart';
import '../utils/helpers.dart';

class LoansController extends GetxController {
  LoansController({LoanService? service})
    : _service = service ?? Get.find<LoanService>();

  final LoanService _service;

  static const scopeActive = 'active';
  static const scopeHistory = 'history';

  final RxString scope = scopeActive.obs;
  final RxList<Loan> active = <Loan>[].obs;
  final RxList<Loan> history = <Loan>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;

  /// True once the active list was fetched at least once.
  final RxBool activeLoaded = false.obs;

  final Map<String, int> _page = {scopeActive: 1, scopeHistory: 1};
  final Map<String, bool> _more = {scopeActive: false, scopeHistory: false};

  RxList<Loan> listFor(String s) => s == scopeHistory ? history : active;
  List<Loan> get current => listFor(scope.value);
  bool hasMore(String s) => _more[s] ?? false;

  void setScope(String value) {
    if (scope.value == value) return;
    scope.value = value;
    load(value);
  }

  /// Fetches page 1 of [s] (defaults to the visible scope).
  Future<void> load([String? s]) async {
    final target = s ?? scope.value;
    final list = listFor(target);
    isLoading.value = list.isEmpty;
    try {
      final page = await _service.list(scope: target);
      list.assignAll(page.items);
      _page[target] = 1;
      _more[target] = page.hasMore;
      if (target == scopeActive) activeLoaded.value = true;
      error.value = '';
    } catch (e) {
      error.value = Helpers.errorText(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    final target = scope.value;
    if (!hasMore(target) || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      final page = await _service.list(
        scope: target,
        page: (_page[target] ?? 1) + 1,
      );
      listFor(target).addAll(page.items);
      _page[target] = (_page[target] ?? 1) + 1;
      _more[target] = page.hasMore;
    } catch (_) {
      _more[target] = false;
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Active loan (any non-final status) for [bookId], if the user has one.
  Loan? activeLoanFor(int bookId) {
    for (final loan in active) {
      if (loan.book?.id == bookId && loan.status.isActive) return loan;
    }
    return null;
  }

  /// Creates a loan request. Throws ApiException (message is Indonesian).
  Future<Loan> request(int bookId) async {
    final loan = await _service.request(bookId);
    active.insert(0, loan);
    return loan;
  }

  Future<Loan> cancel(Loan loan) async {
    final updated = await _service.cancel(loan.id);
    await _afterChange();
    return updated;
  }

  Future<Loan> requestReturn(Loan loan) async {
    final updated = await _service.requestReturn(loan.id);
    await _afterChange();
    return updated;
  }

  Future<void> _afterChange() async {
    await Future.wait([load(scopeActive), load(scopeHistory)]);
  }

  /// Refresh used on tab focus / app resume.
  Future<void> refreshAll() async {
    await Future.wait([
      load(scopeActive),
      if (history.isNotEmpty) load(scopeHistory),
    ]);
  }

  void reset() {
    active.clear();
    history.clear();
    activeLoaded.value = false;
    scope.value = scopeActive;
    error.value = '';
  }
}
