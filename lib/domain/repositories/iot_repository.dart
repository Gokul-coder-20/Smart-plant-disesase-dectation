import '../models/sensor_data.dart';

/// Abstract contract for IoT sensor data.
abstract class IotRepository {
  /// Stream of live sensor readings.
  Stream<SensorData> get sensorStream;

  /// Connect to an IoT device (Bluetooth or WiFi).
  Future<void> connect();

  /// Disconnect from the IoT device.
  Future<void> disconnect();

  /// Whether currently connected.
  bool get isConnected;

  /// Get sensor history from local storage.
  Future<List<SensorData>> getSensorHistory();

  /// Save a sensor reading.
  Future<void> saveSensorReading(SensorData data);
}
