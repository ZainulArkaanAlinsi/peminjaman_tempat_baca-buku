import 'dart:async';
import 'dart:convert';

import 'package:buku_siap_pinjam/services/api_client.dart';
import 'package:buku_siap_pinjam/services/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient clientFor(
  MockClient mock, {
  TokenStore? store,
  Duration timeout = const Duration(seconds: 15),
}) => ApiClient(
  httpClient: mock,
  tokenStore: store ?? MemoryTokenStore(),
  baseUrl: 'http://test.local/api/v1/',
  timeout: timeout,
);

http.Response json(int status, Object body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('sends JSON headers, bearer token and query params', () async {
    late http.Request seen;
    final api = clientFor(
      MockClient((req) async {
        seen = req;
        return json(200, {'data': []});
      }),
    );
    await api.setToken('abc123');
    await api.get('/books', query: {'q': 'bumi', 'page': 2, 'empty': ''});

    expect(seen.url.toString(), 'http://test.local/api/v1/books?q=bumi&page=2');
    expect(seen.headers['Accept'], 'application/json');
    expect(seen.headers['Content-Type'], 'application/json');
    expect(seen.headers['Authorization'], 'Bearer abc123');
  });

  test('omits Authorization without a token and encodes JSON bodies', () async {
    late http.Request seen;
    final api = clientFor(
      MockClient((req) async {
        seen = req;
        return json(201, {'ok': true});
      }),
    );
    final result = await api.post('/loans', body: {'book_id': 3});
    expect(seen.headers.containsKey('Authorization'), isFalse);
    expect(jsonDecode(seen.body), {'book_id': 3});
    expect(result, {'ok': true});
  });

  test('token is persisted in the store and can be reloaded', () async {
    final store = MemoryTokenStore();
    final api = clientFor(MockClient((_) async => json(200, {})), store: store);
    await api.setToken('t1');
    expect(await store.read(), 't1');

    final other = clientFor(
      MockClient((_) async => json(200, {})),
      store: store,
    );
    await other.loadToken();
    expect(other.token, 't1');
    await other.clearToken();
    expect(await store.read(), isNull);
  });

  test('401 with a token clears it and calls onUnauthorized', () async {
    final store = MemoryTokenStore();
    final api = clientFor(
      MockClient((_) async => json(401, {'message': 'Unauthenticated.'})),
      store: store,
    );
    var expired = 0;
    api.onUnauthorized = () => expired++;
    await api.setToken('old');

    await expectLater(
      api.get('/auth/me'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue),
      ),
    );
    expect(expired, 1);
    expect(api.hasToken, isFalse);
    expect(await store.read(), isNull);
  });

  test(
    '401 without a token (e.g. wrong login) does not fire onUnauthorized',
    () async {
      final api = clientFor(MockClient((_) async => json(401, {})));
      var expired = 0;
      api.onUnauthorized = () => expired++;
      await expectLater(api.get('/x'), throwsA(isA<ApiException>()));
      expect(expired, 0);
    },
  );

  test('422 validation maps field errors', () async {
    final api = clientFor(
      MockClient(
        (_) async => json(422, {
          'message': 'The given data was invalid.',
          'errors': {
            'email': ['Email atau kata sandi salah.'],
            'password': ['Terlalu pendek.', 'Harus ada angka.'],
          },
        }),
      ),
    );
    try {
      await api.post('/auth/login', body: {});
      fail('should throw');
    } on ApiException catch (e) {
      expect(e.status, 422);
      expect(e.isValidation, isTrue);
      expect(e.reason, isNull);
      expect(e.errorFor('email'), 'Email atau kata sandi salah.');
      expect(e.fieldErrors['password'], hasLength(2));
      expect(e.errorFor('nama'), isNull);
      expect(e.displayMessage, 'Email atau kata sandi salah.');
    }
  });

  test('422 loan rule keeps the Indonesian message and reason', () async {
    final api = clientFor(
      MockClient(
        (_) async => json(422, {
          'message': 'Semua eksemplar sedang dipinjam. Coba lagi nanti.',
          'reason': 'out_of_stock',
        }),
      ),
    );
    try {
      await api.post('/loans', body: {'book_id': 1});
      fail('should throw');
    } on ApiException catch (e) {
      expect(e.status, 422);
      expect(e.reason, 'out_of_stock');
      expect(e.isValidation, isFalse);
      expect(
        e.displayMessage,
        'Semua eksemplar sedang dipinjam. Coba lagi nanti.',
      );
    }
  });

  test('403 uses the server message (suspended account)', () async {
    final api = clientFor(
      MockClient((_) async => json(403, {'message': 'Akun dinonaktifkan.'})),
    );
    await expectLater(
      api.get('/loans'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 403)
            .having((e) => e.message, 'message', 'Akun dinonaktifkan.'),
      ),
    );
  });

  test('429 and 5xx get friendly messages even for HTML bodies', () async {
    final tooMany = clientFor(MockClient((_) async => json(429, {})));
    await expectLater(
      tooMany.get('/x'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('Terlalu banyak'),
        ),
      ),
    );

    final broken = clientFor(
      MockClient((_) async => http.Response('<html>oops</html>', 500)),
    );
    await expectLater(
      broken.get('/x'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 500)
            .having((e) => e.message, 'message', contains('Server')),
      ),
    );
  });

  test('network failures become the friendly connection message', () async {
    final api = clientFor(
      MockClient((_) async => throw http.ClientException('socket closed')),
    );
    await expectLater(
      api.get('/books'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isNetwork, 'isNetwork', isTrue)
            .having((e) => e.message, 'message', networkErrorMessage),
      ),
    );
    expect(
      networkErrorMessage,
      'Tidak ada koneksi. Periksa internet lalu coba lagi.',
    );
  });

  test('timeouts are reported as network errors', () async {
    final api = clientFor(
      MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(
      api.get('/books'),
      throwsA(
        isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', isTrue),
      ),
    );
  });

  test('empty successful bodies return null', () async {
    final api = clientFor(MockClient((_) async => http.Response('', 204)));
    expect(await api.delete('/favorites/x'), isNull);
  });
}
