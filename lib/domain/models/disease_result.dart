import 'package:hive/hive.dart';


/// Represents the result of a disease detection scan.
@HiveType(typeId: 0)
class DiseaseResult {
  @HiveField(0)
  final String diseaseName;

  @HiveField(1)
  final double confidence;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String treatment;

  @HiveField(4)
  final String prevention;

  @HiveField(5)
  final String imagePath;

  @HiveField(6)
  final DateTime timestamp;

  @HiveField(7)
  final bool isOffline;

  DiseaseResult({
    required this.diseaseName,
    required this.confidence,
    required this.description,
    required this.treatment,
    required this.prevention,
    required this.imagePath,
    required this.timestamp,
    required this.isOffline,
  });

  /// Is the plant healthy (no disease detected)?
  bool get isHealthy => diseaseName.toLowerCase().contains('healthy');

  /// Readable confidence string.
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  /// Human-friendly plant name extracted from the label.
  String get plantName {
    final parts = diseaseName.split('___');
    return parts.isNotEmpty ? parts[0].replaceAll('_', ' ') : diseaseName;
  }

  /// Human-friendly disease name from the label.
  String get diseaseDisplayName {
    final parts = diseaseName.split('___');
    if (parts.length > 1) {
      return parts[1].replaceAll('_', ' ');
    }
    return diseaseName.replaceAll('_', ' ');
  }

  factory DiseaseResult.fromJson(Map<String, dynamic> json) {
    return DiseaseResult(
      diseaseName: json['disease_name'] as String? ?? 'Unknown',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      treatment: json['treatment'] as String? ?? '',
      prevention: json['prevention'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? '',
      timestamp: DateTime.now(),
      isOffline: false,
    );
  }

  Map<String, dynamic> toJson() => {
        'disease_name': diseaseName,
        'confidence': confidence,
        'description': description,
        'treatment': treatment,
        'prevention': prevention,
        'image_path': imagePath,
        'timestamp': timestamp.toIso8601String(),
        'is_offline': isOffline,
      };
}
