import '../models/json_util.dart';
import '../models/loan.dart';
import '../models/paged.dart';
import 'api_client.dart';

class LoanService {
  LoanService(this.api);

  final ApiClient api;

  /// [scope]: `active` or `history`.
  Future<Paged<Loan>> list({String scope = 'active', int page = 1}) async =>
      Paged.fromJson(
        await api.get('/loans', query: {'scope': scope, 'page': page}),
        Loan.fromJson,
      );

  Future<Loan> request(int bookId, {String? note}) async => Loan.fromJson(
    unwrap(await api.post('/loans', body: {'book_id': bookId, 'note': note})),
  );

  Future<Loan> cancel(int id) async =>
      Loan.fromJson(unwrap(await api.post('/loans/$id/cancel')));

  Future<Loan> requestReturn(int id) async =>
      Loan.fromJson(unwrap(await api.post('/loans/$id/return')));
}
