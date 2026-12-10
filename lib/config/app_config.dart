/// Build-time configuration.
///
/// Override with `--dart-define=API_BASE_URL=https://example.com/api/v1`.
/// The default targets the Android emulator talking to a local `php artisan serve`.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}
