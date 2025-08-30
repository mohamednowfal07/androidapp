import 'package:android_app/services/notification_service.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(" Notifications")),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            NotificationService.showNotification(
              title: "Hello ",
              body: "Mohamed Nowfal ",
            );
          },
          child: Text("Show Notification"),
        ),
      ),
    );
  }
}
