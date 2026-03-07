import 'dart:typed_data';
import '../../core/utils/connectivity_service.dart';
import '../../domain/models/disease_result.dart';
import '../../domain/repositories/disease_repository.dart';
import '../../services/api_service.dart';
import '../../services/tflite_service.dart';

/// Concrete implementation that auto-switches between online and offline detection.
class DiseaseRepositoryImpl implements DiseaseRepository {
  final TfliteService _tfliteService;
  final ApiService _apiService;
  final ConnectivityService _connectivityService;

  DiseaseRepositoryImpl({
    required TfliteService tfliteService,
    required ApiService apiService,
    required ConnectivityService connectivityService,
  })  : _tfliteService = tfliteService,
        _apiService = apiService,
        _connectivityService = connectivityService;

  @override
  Future<DiseaseResult> detectDisease(
      Uint8List imageBytes, String imagePath) async {
    final isOnline = await _connectivityService.isOnline;

    if (isOnline) {
      try {
        // Try online first.
        return await _apiService.detectDisease(imageBytes, imagePath);
      } catch (_) {
        // Fall back to offline if API fails.
        return await _tfliteService.detectDisease(imageBytes, imagePath);
      }
    } else {
      // No internet — use offline TFLite.
      return await _tfliteService.detectDisease(imageBytes, imagePath);
    }
  }
}
