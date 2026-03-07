import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/iot_repository_impl.dart';
import '../../domain/models/sensor_data.dart';
import '../../services/bluetooth_service.dart';
import '../../services/mqtt_service.dart';

/// State for the IoT dashboard.
class IotDashboardState {
  final SensorData currentData;
  final List<SensorData> history;
  final bool isConnected;
  final bool isConnecting;
  final String? error;
  final List<String> alerts;

  const IotDashboardState({
    required this.currentData,
    this.history = const [],
    this.isConnected = false,
    this.isConnecting = false,
    this.error,
    this.alerts = const [],
  });

  IotDashboardState copyWith({
    SensorData? currentData,
    List<SensorData>? history,
    bool? isConnected,
    bool? isConnecting,
    String? error,
    List<String>? alerts,
  }) {
    return IotDashboardState(
      currentData: currentData ?? this.currentData,
      history: history ?? this.history,
      isConnected: isConnected ?? this.isConnected,
      isConnecting: isConnecting ?? this.isConnecting,
      error: error,
      alerts: alerts ?? this.alerts,
    );
  }
}

/// Manages IoT sensor dashboard state.
class IotNotifier extends StateNotifier<IotDashboardState> {
  final IotRepositoryImpl _repository;
  StreamSubscription<SensorData>? _sensorSub;

  IotNotifier(this._repository)
      : super(IotDashboardState(currentData: SensorData.empty())) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await _repository.getSensorHistory();
    state = state.copyWith(history: history);
  }

  /// Connect to IoT device.
  Future<void> connect() async {
    state = state.copyWith(isConnecting: true, error: null);

    try {
      await _repository.connect();

      _sensorSub = _repository.sensorStream.listen((data) {
        final alerts = _checkAlerts(data);
        state = state.copyWith(
          currentData: data,
          history: [...state.history, data],
          alerts: alerts,
          isConnected: true,
        );
      });

      state = state.copyWith(isConnecting: false, isConnected: true);
    } catch (e) {
      state = state.copyWith(
        isConnecting: false,
        error: 'Connection failed: $e',
      );
    }
  }

  /// Disconnect from IoT device.
  Future<void> disconnect() async {
    await _sensorSub?.cancel();
    await _repository.disconnect();
    state = state.copyWith(isConnected: false);
  }

  /// Connect MQTT specifically.
  Future<void> connectMqtt({String? broker, int? port}) async {
    state = state.copyWith(isConnecting: true, error: null);
    try {
      final mqttService = MqttService();
      await mqttService.connect(broker: broker, port: port);
      await _repository.connect();

      _sensorSub = _repository.sensorStream.listen((data) {
        final alerts = _checkAlerts(data);
        state = state.copyWith(
          currentData: data,
          history: [...state.history, data],
          alerts: alerts,
          isConnected: true,
        );
      });

      state = state.copyWith(isConnecting: false, isConnected: true);
    } catch (e) {
      state = state.copyWith(
        isConnecting: false,
        error: 'MQTT connection failed: $e',
      );
    }
  }

  List<String> _checkAlerts(SensorData data) {
    final alerts = <String>[];
    if (data.soilMoisture < AppConstants.soilMoistureMin) {
      alerts.add('⚠️ Soil moisture too low: ${data.soilMoisture.toStringAsFixed(1)}%');
    }
    if (data.soilMoisture > AppConstants.soilMoistureMax) {
      alerts.add('⚠️ Soil moisture too high: ${data.soilMoisture.toStringAsFixed(1)}%');
    }
    if (data.temperature > AppConstants.temperatureMax) {
      alerts.add('🌡️ Temperature too high: ${data.temperature.toStringAsFixed(1)}°C');
    }
    if (data.temperature < AppConstants.temperatureMin) {
      alerts.add('🌡️ Temperature too low: ${data.temperature.toStringAsFixed(1)}°C');
    }
    if (data.humidity < AppConstants.humidityMin) {
      alerts.add('💧 Humidity too low: ${data.humidity.toStringAsFixed(1)}%');
    }
    if (data.humidity > AppConstants.humidityMax) {
      alerts.add('💧 Humidity too high: ${data.humidity.toStringAsFixed(1)}%');
    }
    return alerts;
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    super.dispose();
  }
}

/// Provider for IoT dashboard.
final iotProvider =
    StateNotifierProvider<IotNotifier, IotDashboardState>((ref) {
  final repository = IotRepositoryImpl(
    bluetoothService: BluetoothService(),
    mqttService: MqttService(),
  );
  return IotNotifier(repository);
});
