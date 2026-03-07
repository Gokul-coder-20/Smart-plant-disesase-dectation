import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/constants/api_endpoints.dart';
import '../domain/models/disease_result.dart';

/// Service for online disease detection via REST API.
class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors for logging & error handling.
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: true,
      logPrint: (obj) {}, // suppress logs in production
    ));
  }

  /// Send image for disease detection.
  Future<DiseaseResult> detectDisease(
      Uint8List imageBytes, String imagePath) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          imageBytes,
          filename: 'plant_image.jpg',
        ),
      });

      final response = await _dio.post(
        ApiEndpoints.detectDisease,
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return DiseaseResult(
          diseaseName: data['disease_name'] ?? 'Unknown',
          confidence: (data['confidence'] as num?)?.toDouble() ?? 0.0,
          description: data['description'] ?? '',
          treatment: data['treatment'] ?? '',
          prevention: data['prevention'] ?? '',
          imagePath: imagePath,
          timestamp: DateTime.now(),
          isOffline: false,
        );
      } else {
        throw Exception(
            'Server returned status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw Exception(
              'Connection timed out. Please check your internet connection.');
        case DioExceptionType.connectionError:
          throw Exception(
              'Cannot connect to server. Please try again later.');
        case DioExceptionType.badResponse:
          throw Exception(
              'Server error: ${e.response?.statusCode ?? "unknown"}');
        default:
          throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to detect disease online: $e');
    }
  }

  /// Check if the API server is reachable.
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get(ApiEndpoints.healthCheck);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
