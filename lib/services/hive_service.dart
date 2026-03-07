import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';
import '../domain/models/disease_result.dart';
import '../domain/models/disease_result.g.dart';
import '../domain/models/sensor_data.dart';
import '../domain/models/sensor_data.g.dart';

/// Service for local storage using Hive.
class HiveService {
  static bool _initialized = false;

  /// Initialize Hive and register adapters.
  static Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    Hive.registerAdapter(DiseaseResultAdapter());
    Hive.registerAdapter(SensorDataAdapter());

    // Open boxes.
    await Hive.openBox<DiseaseResult>(AppConstants.scanHistoryBox);
    await Hive.openBox<SensorData>(AppConstants.sensorHistoryBox);
    await Hive.openBox(AppConstants.settingsBox);

    _initialized = true;
  }

  // ── Scan History ──

  static Box<DiseaseResult> get _scanBox =>
      Hive.box<DiseaseResult>(AppConstants.scanHistoryBox);

  static Future<void> saveScanResult(DiseaseResult result) async {
    await _scanBox.add(result);
  }

  static List<DiseaseResult> getScanHistory() {
    return _scanBox.values.toList().reversed.toList();
  }

  static Future<void> deleteScan(int index) async {
    await _scanBox.deleteAt(index);
  }

  static Future<void> clearScanHistory() async {
    await _scanBox.clear();
  }

  // ── Sensor History ──

  static Box<SensorData> get _sensorBox =>
      Hive.box<SensorData>(AppConstants.sensorHistoryBox);

  static Future<void> saveSensorReading(SensorData data) async {
    await _sensorBox.add(data);
    // Keep only the last 500 readings to save storage.
    if (_sensorBox.length > 500) {
      await _sensorBox.deleteAt(0);
    }
  }

  static List<SensorData> getSensorHistory() {
    return _sensorBox.values.toList();
  }

  static Future<void> clearSensorHistory() async {
    await _sensorBox.clear();
  }

  // ── Settings ──

  static Box get _settingsBox => Hive.box(AppConstants.settingsBox);

  static bool get isDarkMode => _settingsBox.get('darkMode', defaultValue: false);
  static Future<void> setDarkMode(bool value) => _settingsBox.put('darkMode', value);

  static String get apiBaseUrl =>
      _settingsBox.get('apiBaseUrl', defaultValue: '');
  static Future<void> setApiBaseUrl(String url) =>
      _settingsBox.put('apiBaseUrl', url);
}
