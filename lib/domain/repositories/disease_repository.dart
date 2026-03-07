import 'dart:typed_data';
import '../models/disease_result.dart';

/// Abstract contract for disease detection.
abstract class DiseaseRepository {
  /// Detect disease from image bytes.
  /// Automatically chooses online or offline based on connectivity.
  Future<DiseaseResult> detectDisease(Uint8List imageBytes, String imagePath);
}
