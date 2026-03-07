import 'dart:async';
import 'dart:convert';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../core/constants/app_constants.dart';
import '../domain/models/sensor_data.dart';

/// Service for receiving IoT sensor data via MQTT over WiFi.
class MqttService {
  MqttServerClient? _client;
  StreamController<SensorData>? _sensorController;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  Stream<SensorData> get sensorStream =>
      _sensorController?.stream ?? const Stream.empty();

  /// Connect to an MQTT broker.
  Future<void> connect({
    String? broker,
    int? port,
    String? topic,
  }) async {
    final host = broker ?? AppConstants.mqttDefaultBroker;
    final mqttPort = port ?? AppConstants.mqttDefaultPort;
    final sensorTopic = topic ?? AppConstants.mqttSensorTopic;

    _client = MqttServerClient(host, 'smart_plant_${DateTime.now().millisecondsSinceEpoch}');
    _client!.port = mqttPort;
    _client!.logging(on: false);
    _client!.keepAlivePeriod = 30;
    _client!.autoReconnect = true;
    _client!.onAutoReconnect = _onAutoReconnect;
    _client!.onAutoReconnected = _onAutoReconnected;
    _client!.onDisconnected = _onDisconnected;
    _client!.onConnected = _onConnected;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier('smart_plant_app')
        .withWillQos(MqttQos.atMostOnce)
        .startClean();
    _client!.connectionMessage = connMessage;

    try {
      await _client!.connect();

      if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
        _isConnected = true;
        _sensorController = StreamController<SensorData>.broadcast();

        // Subscribe to sensor topic.
        _client!.subscribe(sensorTopic, MqttQos.atMostOnce);

        // Listen for messages.
        _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
          for (final msg in c) {
            final payload =
                msg.payload as MqttPublishMessage;
            final payloadStr = MqttPublishPayload.bytesToStringAsString(
                payload.payload.message);

            try {
              final json = jsonDecode(payloadStr) as Map<String, dynamic>;
              final sensorData = SensorData.fromJson(json);
              _sensorController?.add(sensorData);
            } catch (_) {
              // Skip malformed messages.
            }
          }
        });
      } else {
        throw Exception(
            'MQTT connection failed: ${_client!.connectionStatus}');
      }
    } catch (e) {
      _isConnected = false;
      throw Exception('MQTT connection error: $e');
    }
  }

  /// Disconnect from the broker.
  Future<void> disconnect() async {
    _client?.disconnect();
    await _sensorController?.close();
    _isConnected = false;
  }

  void _onConnected() {
    _isConnected = true;
  }

  void _onDisconnected() {
    _isConnected = false;
  }

  void _onAutoReconnect() {
    _isConnected = false;
  }

  void _onAutoReconnected() {
    _isConnected = true;
  }
}
