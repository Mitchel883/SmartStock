import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  Stream<AccelerometerEvent> get accelerometer => accelerometerEventStream();

  Stream<GyroscopeEvent> get gyroscope => gyroscopeEventStream();

  static double computeMagnitude(AccelerometerEvent event) {
    return (event.x * event.x + event.y * event.y + event.z * event.z);
  }

  static bool isShaking(double magnitude, {double threshold = 30.0}) {
    return magnitude > threshold;
  }
}
