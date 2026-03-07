import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/image_utils.dart';
import '../domain/models/disease_result.dart';

/// Service for offline plant disease detection using TensorFlow Lite.
class TfliteService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// Load the TFLite model and labels from assets.
  Future<void> loadModel() async {
    if (_isLoaded) return;

    try {
      _interpreter = await Interpreter.fromAsset(
        AppConstants.modelPath.replaceFirst('assets/', ''),
      );

      final labelData = await rootBundle.loadString(AppConstants.labelsPath);
      _labels = labelData
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      _isLoaded = true;
    } catch (e) {
      throw Exception('Failed to load TFLite model: $e');
    }
  }

  /// Run inference on image bytes.
  Future<DiseaseResult> detectDisease(
      Uint8List imageBytes, String imagePath) async {
    if (!_isLoaded || _interpreter == null) {
      await loadModel();
    }

    // Preprocess image in isolate.
    final Float32List inputData = await ImageUtils.preprocessForModel(imageBytes);

    // Reshape for model input: [1, 224, 224, 3]
    final input = inputData.reshape([
      1,
      AppConstants.modelInputSize,
      AppConstants.modelInputSize,
      3,
    ]);

    // Prepare output buffer.
    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final numClasses = outputShape.last;
    final output = List.filled(numClasses, 0.0).reshape([1, numClasses]);

    // Run inference.
    _interpreter!.run(input, output);

    // Extract results.
    final List<double> scores = (output[0] as List).cast<double>();

    // Find top prediction.
    int maxIdx = 0;
    double maxScore = scores[0];
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > maxScore) {
        maxScore = scores[i];
        maxIdx = i;
      }
    }

    final String diseaseName =
        maxIdx < _labels.length ? _labels[maxIdx] : 'Unknown ($maxIdx)';

    final info = _getDiseaseInfo(diseaseName);

    return DiseaseResult(
      diseaseName: diseaseName,
      confidence: maxScore,
      description: info['description']!,
      treatment: info['treatment']!,
      prevention: info['prevention']!,
      imagePath: imagePath,
      timestamp: DateTime.now(),
      isOffline: true,
    );
  }

  /// Dispose interpreter.
  void dispose() {
    _interpreter?.close();
    _isLoaded = false;
  }

  /// Knowledge base for common plant diseases.
  Map<String, String> _getDiseaseInfo(String label) {
    final Map<String, Map<String, String>> database = {
      'Apple___Apple_scab': {
        'description':
            'Apple scab is a fungal disease caused by Venturia inaequalis. It creates dark, scabby lesions on leaves and fruit.',
        'treatment':
            'Apply fungicides such as captan or myclobutanil. Remove and destroy infected leaves and fruit.',
        'prevention':
            'Plant resistant varieties. Rake and destroy fallen leaves in autumn. Ensure good air circulation.',
      },
      'Apple___Black_rot': {
        'description':
            'Black rot is caused by the fungus Botryosphaeria obtusa. It causes leaf spots, fruit rot, and cankers on branches.',
        'treatment':
            'Prune out dead or infected branches. Apply fungicides during the growing season.',
        'prevention':
            'Remove mummified fruits. Practice good sanitation. Avoid wounding trees.',
      },
      'Apple___Cedar_apple_rust': {
        'description':
            'Cedar apple rust is caused by Gymnosporangium juniperi-virginianae. It requires juniper/cedar and apple hosts.',
        'treatment':
            'Apply fungicides (myclobutanil) at pink bud stage. Remove nearby cedar trees if possible.',
        'prevention':
            'Plant resistant apple varieties. Remove nearby junipers within a 2-mile radius.',
      },
      'Tomato___Early_blight': {
        'description':
            'Early blight is caused by Alternaria solani. It creates concentric ring patterns on lower leaves.',
        'treatment':
            'Apply chlorothalonil or copper-based fungicides. Remove infected leaves promptly.',
        'prevention':
            'Use disease-free seeds. Rotate crops. Mulch around plants. Avoid overhead watering.',
      },
      'Tomato___Late_blight': {
        'description':
            'Late blight is caused by Phytophthora infestans. It causes water-soaked lesions on leaves and stems.',
        'treatment':
            'Apply mancozeb or chlorothalonil immediately. Remove and destroy all infected plants.',
        'prevention':
            'Use certified disease-free seeds. Improve air circulation. Avoid overhead irrigation.',
      },
      'Tomato___Leaf_Mold': {
        'description':
            'Leaf mold is caused by Passalora fulva. It appears as pale greenish-yellow spots on upper leaf surfaces.',
        'treatment':
            'Apply fungicides. Improve greenhouse ventilation. Remove infected leaves.',
        'prevention':
            'Reduce humidity below 85%. Increase spacing. Use resistant varieties.',
      },
      'Potato___Early_blight': {
        'description':
            'Potato early blight causes dark, concentric ring lesions on leaves, reducing yield significantly.',
        'treatment':
            'Apply protectant fungicides regularly. Remove infected foliage.',
        'prevention':
            'Use certified seed potatoes. Rotate crops on 2-3 year cycles. Maintain adequate fertility.',
      },
      'Potato___Late_blight': {
        'description':
            'Potato late blight can devastate entire fields. It causes water-soaked lesions that rapidly expand.',
        'treatment':
            'Apply systemic fungicides immediately upon detection. Destroy infected tubers.',
        'prevention':
            'Plant resistant varieties. Eliminate cull piles. Scout fields regularly.',
      },
      'Corn___Common_rust': {
        'description':
            'Common rust in corn is caused by Puccinia sorghi. It produces small, circular reddish-brown pustules.',
        'treatment':
            'Apply foliar fungicides if detected before tasseling. Usually, late infections do not require treatment.',
        'prevention':
            'Plant resistant hybrids. Early planting can help avoid peak spore periods.',
      },
      'Grape___Black_rot': {
        'description':
            'Grape black rot is caused by Guignardia bidwellii. It causes brown lesions on leaves and shriveled fruit.',
        'treatment':
            'Apply myclobutanil or mancozeb from bud break through veraison.',
        'prevention':
            'Remove mummified berries. Prune for air circulation. Practice canopy management.',
      },
    };

    // Check exact match first.
    if (database.containsKey(label)) return database[label]!;

    // Check if it's a healthy label.
    if (label.toLowerCase().contains('healthy')) {
      return {
        'description':
            'The plant appears healthy with no visible disease symptoms detected.',
        'treatment': 'No treatment needed. Continue regular plant care and monitoring.',
        'prevention':
            'Maintain proper watering, fertilization, and pest management practices.',
      };
    }

    // Default response for unlisted diseases.
    return {
      'description':
          'Disease detected: ${label.replaceAll('_', ' ')}. Consult a local agriculture expert for detailed analysis.',
      'treatment':
          'Apply appropriate fungicide or pesticide based on expert recommendation. Isolate infected plants.',
      'prevention':
          'Practice crop rotation, use disease-resistant varieties, and maintain good field hygiene.',
    };
  }
}
