/// API endpoint configuration.
class ApiEndpoints {
  ApiEndpoints._();

  // Base URL — change to your deployed server
  static const String baseUrl = 'https://your-api-server.com/api/v1';

  // Endpoints
  static const String detectDisease = '/detect';
  static const String healthCheck = '/health';
}
