import '../models/sensor_data.dart';
import '../repositories/iot_repository.dart';

/// Use case: Fetch and stream sensor data from IoT device.
class FetchSensorDataUseCase {
  final IotRepository _repository;

  FetchSensorDataUseCase(this._repository);

  Stream<SensorData> call() => _repository.sensorStream;

  Future<void> connect() => _repository.connect();

  Future<void> disconnect() => _repository.disconnect();

  bool get isConnected => _repository.isConnected;

  Future<List<SensorData>> getHistory() => _repository.getSensorHistory();
}
