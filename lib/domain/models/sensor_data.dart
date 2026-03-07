import 'package:hive/hive.dart';


/// Represents a single reading from IoT agriculture sensors.
@HiveType(typeId: 1)
class SensorData {
  @HiveField(0)
  final double soilMoisture;

  @HiveField(1)
  final double temperature;

  @HiveField(2)
  final double humidity;

  @HiveField(3)
  final double leafWetness;

  @HiveField(4)
  final DateTime timestamp;

  SensorData({
    required this.soilMoisture,
    required this.temperature,
    required this.humidity,
    required this.leafWetness,
    required this.timestamp,
  });

  factory SensorData.empty() => SensorData(
        soilMoisture: 0,
        temperature: 0,
        humidity: 0,
        leafWetness: 0,
        timestamp: DateTime.now(),
      );

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      soilMoisture: (json['soil_moisture'] as num?)?.toDouble() ?? 0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 0,
      leafWetness: (json['leaf_wetness'] as num?)?.toDouble() ?? 0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'soil_moisture': soilMoisture,
        'temperature': temperature,
        'humidity': humidity,
        'leaf_wetness': leafWetness,
        'timestamp': timestamp.toIso8601String(),
      };
}
