class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://v1.american-football.api-sports.io';

  static const String apiKey = '4fb6a70a6c65584b4cacd0229422a77b';
  // String.fromEnvironment(
  //   'API_SPORTS_KEY',
  //   defaultValue: '',
  // );

  static bool get hasApiKey => apiKey.isNotEmpty;
}
