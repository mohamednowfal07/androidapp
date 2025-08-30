import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseMessageScreen extends StatefulWidget {
  const FirebaseMessageScreen({super.key});

  @override
  State<FirebaseMessageScreen> createState() => _FirebaseMessageScreenState();
}

class _FirebaseMessageScreenState extends State<FirebaseMessageScreen> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final List<Map<String, String>> _messages = [];
  String? _token;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    // Request permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get FCM token (only shown in UI, not printed)
    _token = await _messaging.getToken();
    setState(() {});

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleMessage(message, "Foreground");
      _showLocalNotification(message);
    });

    // When app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessage(message, "OpenedApp");
    });

    // Local notifications setup
    const AndroidInitializationSettings initAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
        InitializationSettings(android: initAndroid);
    await flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  void _handleMessage(RemoteMessage message, String source) {
    // Extract values
    final title = message.notification?.title ?? "No Title";
    final body = message.notification?.body ?? "No Body";
    final data = message.data;

    // Print all values in terminal (except token)
    print(" Message Source: $source");
    print(" Title: $title");
    print(" Body: $body");
    if (data.isNotEmpty) {
      print("Data Payload:");
      data.forEach((key, value) {
        print("   $key : $value");
      });
    }

    // Add to UI list
    setState(() {
      _messages.insert(0, {
        "title": title,
        "body": body,
        "source": source,
      });
    });
  }

  void _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      message.notification?.title ?? "No Title",
      message.notification?.body ?? "No Body",
      details,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase Messages")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "🔑 FCM Token:\n$_token",
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const Divider(),
            const Text("📩 Received Messages",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: _messages.isEmpty
                  ? const Center(child: Text("No messages received yet"))
                  : ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        return Card(
                          child: ListTile(
                            title: Text(msg["title"] ?? ""),
                            subtitle: Text(msg["body"] ?? ""),
                            trailing: Text(msg["source"] ?? ""),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
