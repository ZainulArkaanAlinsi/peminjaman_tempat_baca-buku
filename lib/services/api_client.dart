import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'token_store.dart';

const networkErrorMessage =
    'Tidak ada koneksi. Periksa internet lalu coba lagi.';

/// Error returned by (or on the way to) the API.
class ApiException implements Exception {
  ApiException({
    required this.status,
    required this.message,
    this.fieldErrors = const {},
    this.reason,
  });

  /// HTTP status; 0 means the request never reached the server.
  final int status;
  final String message;
  final Map<String, List<String>> fieldErrors;

  /// Set for loan rule violations (422 with `reason`).
  final String? reason;

  bool get isUnauthorized => status == 401;
  bool get isNetwork => status == 0;
  bool get isValidation => status == 422 && fieldErrors.isNotEmpty;

  /// First message for [field], if any.
  String? errorFor(String field) {
    final list = fieldErrors[field];
    return list == null || list.isEmpty ? null : list.first;
  }

  /// Text safe to show to the user.
  String get displayMessage {
    if (isValidation) {
      final first = fieldErrors.values.first;
      if (first.isNotEmpty) return first.first;
    }
    return message;
  }

  @override
  String toString() => 'ApiException($status, $message)';
}

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStore? tokenStore,
    String? baseUrl,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client(),
       _store = tokenStore ?? SecureTokenStore(),
       baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).replaceAll(
         RegExp(r'/+$'),
         '',
       );

  final http.Client _http;
  final TokenStore _store;
  final String baseUrl;
  final Duration timeout;

  String? _token;

  /// Called after a 401 on a request that carried a token (session expired).
  void Function()? onUnauthorized;

  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;

  Future<void> loadToken() async => _token = await _store.read();

  Future<void> setToken(String token) async {
    _token = token;
    await _store.write(token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _store.clear();
  }

  Uri _uri(String path, Map<String, dynamic>? query) {
    final clean = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) clean[k] = '$v';
    });
    return Uri.parse(
      '$baseUrl${path.startsWith('/') ? path : '/$path'}',
    ).replace(queryParameters: clean.isEmpty ? null : clean);
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (hasToken) 'Authorization': 'Bearer $_token',
  };

  /// Returns the decoded JSON body (usually a Map), or null for empty bodies.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    final request = http.Request(method, _uri(path, query))
      ..headers.addAll(_headers);
    if (body != null) request.body = jsonEncode(body);
    final hadToken = hasToken;

    http.Response response;
    try {
      final streamed = await _http.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw ApiException(status: 0, message: networkErrorMessage);
    } on http.ClientException {
      throw ApiException(status: 0, message: networkErrorMessage);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(status: 0, message: networkErrorMessage);
    }

    final status = response.statusCode;
    dynamic json;
    if (response.body.isNotEmpty) {
      try {
        json = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        json = null;
      }
    }
    if (status >= 200 && status < 300) return json;

    final error = mapError(status, json);
    if (status == 401 && hadToken) {
      await clearToken();
      onUnauthorized?.call();
    }
    throw error;
  }

  /// Maps an error response to an [ApiException]. Public for testing.
  static ApiException mapError(int status, dynamic json) {
    final map = json is Map ? json : const {};
    final serverMessage = map['message'] is String
        ? map['message'] as String
        : null;

    final fieldErrors = <String, List<String>>{};
    final errors = map['errors'];
    if (errors is Map) {
      errors.forEach((key, value) {
        if (value is List) {
          fieldErrors['$key'] = value.map((e) => '$e').toList();
        } else if (value != null) {
          fieldErrors['$key'] = ['$value'];
        }
      });
    }

    final message = switch (status) {
      401 => 'Sesi berakhir. Silakan masuk lagi.',
      403 => serverMessage ?? 'Kamu tidak punya akses untuk ini.',
      404 => serverMessage ?? 'Data tidak ditemukan.',
      429 => 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      >= 500 => 'Server sedang bermasalah. Coba lagi nanti.',
      _ => serverMessage ?? 'Terjadi kesalahan ($status).',
    };

    return ApiException(
      status: status,
      message: message,
      fieldErrors: fieldErrors,
      reason: map['reason'] is String ? map['reason'] as String : null,
    );
  }

  void dispose() => _http.close();
}
