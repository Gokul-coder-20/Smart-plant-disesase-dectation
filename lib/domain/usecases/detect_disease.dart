import 'dart:typed_data';
import '../models/disease_result.dart';
import '../repositories/disease_repository.dart';

/// Use case: Detect plant disease from an image.
class DetectDiseaseUseCase {
  final DiseaseRepository _repository;

  DetectDiseaseUseCase(this._repository);

  Future<DiseaseResult> call(Uint8List imageBytes, String imagePath) {
    return _repository.detectDisease(imageBytes, imagePath);
  }
}
