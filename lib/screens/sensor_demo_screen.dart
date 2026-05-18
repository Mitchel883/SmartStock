import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../widgets/sensor_reader.dart';

class SensorDemoScreen extends StatefulWidget {
  const SensorDemoScreen({super.key});

  @override
  State<SensorDemoScreen> createState() => _SensorDemoScreenState();
}

class _SensorDemoScreenState extends State<SensorDemoScreen> {
  AccelerometerEvent? _accelEvent;
  GyroscopeEvent? _gyroEvent;
  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;

  @override
  void initState() {
    super.initState();
    _accelSub = accelerometerEventStream().listen((e) {
      if (mounted) setState(() => _accelEvent = e);
    });
    _gyroSub = gyroscopeEventStream().listen((e) {
      if (mounted) setState(() => _gyroEvent = e);
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Demo de Sensores'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionHeader('Acelerómetro', Icons.speed, theme),
          const SizedBox(height: 12),
          _buildAccelerometerSection(theme),
          const SizedBox(height: 32),
          _sectionHeader('Giroscopio', Icons.rotate_right, theme),
          const SizedBox(height: 12),
          _buildGyroscopeSection(theme),
          const SizedBox(height: 24),
          _buildInfoCard(theme),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleLarge),
      ],
    );
  }

  Widget _buildAccelerometerSection(ThemeData theme) {
    final e = _accelEvent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SensorReader(label: 'Eje X', value: e?.x ?? 0, color: Colors.red),
            const SizedBox(height: 12),
            SensorReader(label: 'Eje Y', value: e?.y ?? 0, color: Colors.green),
            const SizedBox(height: 12),
            SensorReader(label: 'Eje Z', value: e?.z ?? 0, color: Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildGyroscopeSection(ThemeData theme) {
    final e = _gyroEvent;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SensorReader(
              label: 'Eje X',
              value: e?.x ?? 0,
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            SensorReader(
              label: 'Eje Y',
              value: e?.y ?? 0,
              color: Colors.purple,
            ),
            const SizedBox(height: 12),
            SensorReader(label: 'Eje Z', value: e?.z ?? 0, color: Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('¿Cómo funciona?', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '• El acelerómetro mide la aceleración lineal en m/s².\n'
              '• Valores cercanos a 0 indican movimiento libre.\n'
              '• El valor Z suele ser ~9.8 (gravedad) en reposo.\n'
              '• El giroscopio mide velocidad angular en rad/s.\n'
              '• Útil para detectar rotaciones e inclinaciones.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
