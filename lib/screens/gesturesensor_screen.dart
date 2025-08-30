import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:async';

class SensorScreen extends StatefulWidget {
  @override
  _SensorScreenState createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  StreamSubscription? _accelerometerSubscription;
  String _detectedDirection = "📱 No Shake Detected";

  @override
  void initState() {
    super.initState();

    _accelerometerSubscription =
        // ignore: deprecated_member_use
        accelerometerEvents.listen((AccelerometerEvent event) {
      setState(() {
        _detectedDirection = _detectShakeDirection(event.x, event.y, event.z);
      });
    });
  }

  String _detectShakeDirection(double x, double y, double z) {
    double threshold = 12.0; // sensitivity

    if (x > threshold) {
      return "RIGHT";
    } else if (x < -threshold) {
      return "LEFT";
    } else if (y.abs() > threshold) {
      return "UPDOWN";
    }
    return " Stable";
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Phone Shake Detector")),
      body: Center(
        child: Text(
          _detectedDirection,
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
        ),
      ),
    );
  }
}
