import 'dart:async';
import '../../domain/models/sensor_data.dart';
import '../../domain/repositories/iot_repository.dart';
import '../../services/bluetooth_service.dart';
import '../../services/hive_service.dart';
import '../../services/mqtt_service.dart';

/// Concrete implementation that aggregates Bluetooth and/or MQTT sensor data.
class IotRepositoryImpl implements IotRepository {
  final BluetoothService _bluetoothService;
  final MqttService _mqttService;

  final StreamController<SensorData> _mergedController =
      StreamController<SensorData>.broadcast();

  StreamSubscription? _bleSub;
  StreamSubscription? _mqttSub;

  IotRepositoryImpl({
    required BluetoothService bluetoothService,
    required MqttService mqttService,
  })  : _bluetoothService = bluetoothService,
        _mqttService = mqttService;

  @override
  Stream<SensorData> get sensorStream => _mergedController.stream;

  @override
  bool get isConnected =>
      _bluetoothService.isConnected || _mqttService.isConnected;

  @override
  Future<void> connect() async {
    // Listen to whichever source connects.
    _bleSub = _bluetoothService.sensorStream.listen((data) {
      _mergedController.add(data);
      saveSensorReading(data);
    });

    _mqttSub = _mqttService.sensorStream.listen((data) {
      _mergedController.add(data);
      saveSensorReading(data);
    });
  }

  @override
  Future<void> disconnect() async {
    await _bleSub?.cancel();
    await _mqttSub?.cancel();
    await _bluetoothService.disconnect();
    await _mqttService.disconnect();
  }

  @override
  Future<List<SensorData>> getSensorHistory() async {
    return HiveService.getSensorHistory();
  }

  @override
  Future<void> saveSensorReading(SensorData data) async {
    await HiveService.saveSensorReading(data);
  }
}
