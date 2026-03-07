/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'Smart Plant Doctor';
  static const String appTagline = 'AI-Powered Disease Detection for Farmers';

  // TFLite Model
  static const String modelPath = 'assets/models/plant_disease_model.tflite';
  static const String labelsPath = 'assets/models/labels.txt';
  static const int modelInputSize = 224;

  // Image
  static const int imageQuality = 70;
  static const int maxImageWidth = 1024;

  // IoT Thresholds
  static const double soilMoistureMin = 20.0;
  static const double soilMoistureMax = 80.0;
  static const double temperatureMin = 10.0;
  static const double temperatureMax = 40.0;
  static const double humidityMin = 30.0;
  static const double humidityMax = 90.0;

  // Bluetooth
  static const String bleServiceUuid = '12345678-1234-1234-1234-123456789abc';
  static const String bleSensorCharUuid = 'abcd1234-ab12-cd34-ef56-abcdef123456';

  // MQTT
  static const String mqttDefaultBroker = '192.168.1.100';
  static const int mqttDefaultPort = 1883;
  static const String mqttSensorTopic = 'smart_farm/sensors';

  // Hive Boxes
  static const String scanHistoryBox = 'scan_history';
  static const String sensorHistoryBox = 'sensor_history';
  static const String settingsBox = 'settings';
}
