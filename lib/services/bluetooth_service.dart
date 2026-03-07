import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../core/constants/app_constants.dart';
import '../domain/models/sensor_data.dart';

/// Service for receiving IoT sensor data via Bluetooth Low Energy (BLE).
class BluetoothService {
  BluetoothDevice? _connectedDevice;
  StreamController<SensorData>? _sensorController;
  StreamSubscription? _characteristicSubscription;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  Stream<SensorData> get sensorStream =>
      _sensorController?.stream ?? const Stream.empty();

  /// Scan for BLE devices and return the first matching device.
  Future<List<ScanResult>> scanDevices({Duration timeout = const Duration(seconds: 5)}) async {
    final results = <ScanResult>[];

    await FlutterBluePlus.startScan(timeout: timeout);

    await for (final r in FlutterBluePlus.scanResults) {
      results.addAll(r);
    }

    return results;
  }

  /// Connect to a specific BLE device.
  Future<void> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;
      _isConnected = true;

      _sensorController = StreamController<SensorData>.broadcast();

      // Discover services and subscribe to sensor characteristic.
      final services = await device.discoverServices();
      for (final service in services) {
        if (service.uuid.toString() == AppConstants.bleServiceUuid) {
          for (final characteristic in service.characteristics) {
            if (characteristic.uuid.toString() ==
                AppConstants.bleSensorCharUuid) {
              await characteristic.setNotifyValue(true);
              _characteristicSubscription =
                  characteristic.lastValueStream.listen((value) {
                try {
                  final jsonStr = utf8.decode(value);
                  final json = jsonDecode(jsonStr) as Map<String, dynamic>;
                  final sensorData = SensorData.fromJson(json);
                  _sensorController?.add(sensorData);
                } catch (e) {
                  // If not JSON, try parsing raw bytes.
                  if (value.length >= 16) {
                    final bytes = Uint8List.fromList(value);
                    final byteData = bytes.buffer.asByteData();
                    _sensorController?.add(SensorData(
                      soilMoisture: byteData.getFloat32(0, Endian.little),
                      temperature: byteData.getFloat32(4, Endian.little),
                      humidity: byteData.getFloat32(8, Endian.little),
                      leafWetness: byteData.getFloat32(12, Endian.little),
                      timestamp: DateTime.now(),
                    ));
                  }
                }
              });
              break;
            }
          }
          break;
        }
      }
    } catch (e) {
      _isConnected = false;
      throw Exception('Bluetooth connection failed: $e');
    }
  }

  /// Disconnect the current device.
  Future<void> disconnect() async {
    await _characteristicSubscription?.cancel();
    await _connectedDevice?.disconnect();
    await _sensorController?.close();
    _isConnected = false;
    _connectedDevice = null;
  }

  /// Check if Bluetooth is available and on.
  Future<bool> isBluetoothAvailable() async {
    return await FlutterBluePlus.isSupported;
  }
}
