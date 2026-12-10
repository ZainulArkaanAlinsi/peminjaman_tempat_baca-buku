import '../models/json_util.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  AuthService(this.api);

  final ApiClient api;

  Future<User> login(String email, String password) async {
    final json = await api.post(
      '/auth/login',
      body: {'email': email, 'password': password, 'device_name': _device},
    );
    return _store(json);
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final json = await api.post(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': _device,
      },
    );
    return _store(json);
  }

  Future<User> _store(dynamic json) async {
    final map = json as Map<String, dynamic>;
    await api.setToken('${map['token']}');
    return User.fromJson(unwrap(map['user']));
  }

  /// Validates the stored token. Throws [ApiException] (401 clears the token).
  Future<User> me() async => User.fromJson(unwrap(await api.get('/auth/me')));

  Future<User> updateProfile({
    required String name,
    required String email,
    String? phone,
  }) async => User.fromJson(
    unwrap(
      await api.put(
        '/auth/profile',
        body: {'name': name, 'email': email, 'phone': phone},
      ),
    ),
  );

  Future<void> logout() async {
    try {
      await api.post('/auth/logout');
    } finally {
      await api.clearToken();
    }
  }

  static const _device = 'buku-siap-pinjam-app';
}
