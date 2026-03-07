import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../providers/iot_provider.dart';
import '../widgets/sensor_card.dart';

/// Dashboard for IoT sensor data with live values, charts, and alerts.
class IotDashboardScreen extends ConsumerWidget {
  const IotDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iotState = ref.watch(iotProvider);
    final data = iotState.currentData;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'IoT Dashboard',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      _ConnectionBadge(
                        isConnected: iotState.isConnected,
                        isConnecting: iotState.isConnecting,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Smart Farming Sensors',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          // ── Connect Button ──
          if (!iotState.isConnected)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: iotState.isConnecting
                            ? null
                            : () => ref.read(iotProvider.notifier).connect(),
                        icon: const Icon(Icons.bluetooth),
                        label: Text(
                          iotState.isConnecting ? 'Connecting...' : 'Connect Bluetooth',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: iotState.isConnecting
                            ? null
                            : () => _showMqttDialog(context, ref),
                        icon: const Icon(Icons.wifi),
                        label: const Text('Connect WiFi'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          side: const BorderSide(color: AppColors.primaryGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Alerts ──
          if (iotState.alerts.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warning.withAlpha(60)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: iotState.alerts
                      .map((alert) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              alert,
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),

          // ── Error ──
          if (iotState.error != null)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  iotState.error!,
                  style: TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            ),

          // ── Sensor Grid ──
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              delegate: SliverChildListDelegate([
                SensorCard(
                  title: 'Soil Moisture',
                  value: data.soilMoisture.toStringAsFixed(1),
                  unit: '%',
                  icon: Icons.water_drop,
                  color: const Color(0xFF1E88E5),
                  percentage: data.soilMoisture / 100,
                  isAlert: data.soilMoisture < AppConstants.soilMoistureMin ||
                      data.soilMoisture > AppConstants.soilMoistureMax,
                ),
                SensorCard(
                  title: 'Temperature',
                  value: data.temperature.toStringAsFixed(1),
                  unit: '°C',
                  icon: Icons.thermostat,
                  color: const Color(0xFFE53935),
                  percentage: (data.temperature / 50).clamp(0.0, 1.0),
                  isAlert: data.temperature < AppConstants.temperatureMin ||
                      data.temperature > AppConstants.temperatureMax,
                ),
                SensorCard(
                  title: 'Humidity',
                  value: data.humidity.toStringAsFixed(1),
                  unit: '%',
                  icon: Icons.cloud,
                  color: const Color(0xFF00ACC1),
                  percentage: data.humidity / 100,
                  isAlert: data.humidity < AppConstants.humidityMin ||
                      data.humidity > AppConstants.humidityMax,
                ),
                SensorCard(
                  title: 'Leaf Wetness',
                  value: data.leafWetness.toStringAsFixed(1),
                  unit: '%',
                  icon: Icons.eco,
                  color: AppColors.primaryGreen,
                  percentage: data.leafWetness / 100,
                ),
              ]),
            ),
          ),

          // ── History Chart ──
          if (iotState.history.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sensor Trends',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _SensorChart(history: iotState.history),
                    ),
                  ],
                ),
              ),
            ),

          // ── Disconnect button ──
          if (iotState.isConnected)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(iotProvider.notifier).disconnect(),
                  icon: const Icon(Icons.link_off),
                  label: const Text('Disconnect'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(double.infinity, 56),
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _showMqttDialog(BuildContext context, WidgetRef ref) {
    final brokerController =
        TextEditingController(text: AppConstants.mqttDefaultBroker);
    final portController =
        TextEditingController(text: AppConstants.mqttDefaultPort.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connect via WiFi (MQTT)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: brokerController,
              decoration: const InputDecoration(labelText: 'Broker Address'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: portController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Port'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(iotProvider.notifier).connectMqtt(
                    broker: brokerController.text,
                    port: int.tryParse(portController.text),
                  );
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  final bool isConnected;
  final bool isConnecting;

  const _ConnectionBadge({
    required this.isConnected,
    required this.isConnecting,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String text;

    if (isConnecting) {
      color = AppColors.warning;
      text = 'Connecting';
    } else if (isConnected) {
      color = AppColors.success;
      text = 'Connected';
    } else {
      color = AppColors.textLight;
      text = 'Disconnected';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorChart extends StatelessWidget {
  final List history;

  const _SensorChart({required this.history});

  @override
  Widget build(BuildContext context) {
    // Show last 20 data points.
    final recent = history.length > 20
        ? history.sublist(history.length - 20)
        : history;

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          _lineData(recent, (d) => d.temperature, const Color(0xFFE53935)),
          _lineData(recent, (d) => d.humidity, const Color(0xFF00ACC1)),
          _lineData(recent, (d) => d.soilMoisture, const Color(0xFF1E88E5)),
        ],
      ),
    );
  }

  LineChartBarData _lineData(
    List data,
    double Function(dynamic) getValue,
    Color color,
  ) {
    return LineChartBarData(
      spots: List.generate(
        data.length,
        (i) => FlSpot(i.toDouble(), getValue(data[i])),
      ),
      isCurved: true,
      color: color,
      barWidth: 2,
      dotData: FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withAlpha(25),
      ),
    );
  }
}
