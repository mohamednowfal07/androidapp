// import 'package:flutter/material.dart';
// import 'package:inventory_project/cart_screen.dart';
// import 'package:inventory_project/home_screen.dart';
// import 'package:inventory_project/productdetails_screen.dart';
// import 'package:inventory_project/profile_screen.dart';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Inventory App',
//       home: MainScreen(),
//     );
//   }
// }

// ignore_for_file: dangling_library_doc_comments, await_only_futures, unused_import

//////////Toggle Switch//////////////
import 'package:android_app/providers/cart_provider.dart';
import 'package:android_app/providers/theme_provider.dart';
import 'package:android_app/screens/cart_screen.dart';
import 'package:android_app/screens/home_screen.dart';
import 'package:android_app/screens/productlist_screen.dart';
import 'package:android_app/screens/profile_screen.dart';
import 'package:android_app/screens/splash_screen.dart';
import 'package:android_app/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage messgae) async {
  await Firebase.initializeApp();
  print("Bg message: ${messgae.notification?.title}");
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await Firebase.initializeApp(

      // options: FirebaseOptions(
      //   apiKey: "AIzaSyAUmGCj3WZr_HTXQmP-oALH7yzeqbFbvKM",
      //   appId: "1:770547533854:web:e1eedbd175cc3ef930860f",
      //   messagingSenderId: "770547533854",
      //   projectId: "androidapp-31688",
      // ),
      );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  //local notification setup
  const AndroidInitializationSettings initAndroid =
      AndroidInitializationSettings("@mipmap/ic_launcher");

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      child: Consumer<ThemeProvider>(builder: (context, Theme, child) {
        final themeProvider = Provider.of<ThemeProvider>(context);

        return MaterialApp(
          title: 'Android app',
          themeMode: themeProvider.themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.deepPurple,
          ),
          home: SplashScreen(),
          debugShowCheckedModeBanner: false,
        );
      }),
    );
  }
}

class MainScreen extends StatefulWidget {
  final User? user;
  MainScreen({this.user, super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _token;
  @override
  void initState() {
    super.initState();
    _requestPermission();
    _getToken();
    _listenFCMMessages();
  }

  void _requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print("🔑 Permission: ${settings.authorizationStatus}");
  }

  void _getToken() async {
    String? token = await _messaging.getToken();
    setState(() => _token = token);
    print(" FCM Token: $_token");
  }

  void _listenFCMMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print(" Foreground: ${message.notification?.title}");

      // Show as local notification
      _showNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print(" Notification clicked: ${message.notification?.title}");
    });
  }

  void _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'default_channel',
      'General',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      message.notification?.title ?? 'No Title',
      message.notification?.body ?? 'No Body',
      details,
    );
  }

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(user: widget.user),
      // ProductScreen(),
      ProductListScreen(),
      CartScreen(),
      ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text("Inventory App"),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.blueAccent,
        backgroundColor: Colors.black12,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.shop), label: "Products"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      backgroundColor: Colors.blue,
    );
  }
}
