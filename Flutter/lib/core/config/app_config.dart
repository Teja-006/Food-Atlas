class AppConfig {
  /// Base URL of the Food Atlas FastAPI backend.
  /// Override at run time with: --dart-define=API_BASE_URL=https://your-api.onrender.com
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );
}
