// ignore_for_file: unnecessary_null_comparison

import 'package:android_app/main.dart';
import 'package:android_app/providers/theme_provider.dart';
import 'package:android_app/screens/login_auth_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final User? user;

  HomeScreen({this.user, super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? username = "";
  @override
  void initState() {
    super.initState();
    loadUsername();
  }

  void loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username');
    });
  }

  void logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        actions: [
          Switch(
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              }),
        ],
      ),
      drawer: Drawer(
          backgroundColor: const Color.fromARGB(255, 174, 174, 174),
          child: Column(children: [
            SizedBox(
              height: 40,
            ),
            if (widget.user!.photoURL.toString() != null)
              CircleAvatar(
                radius: 40,
                backgroundImage: AssetImage("assets/images/spider logo.jpg"),
              )
            else
              CircleAvatar(
                radius: 40,
              ),
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.transparent),
              child: Text(widget.user!.email.toString(),
                  style: TextStyle(fontSize: 15, color: Colors.indigo)),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => AuthScreen()),
                    (route) => false);
              },
              child: Text('Logout'),
            ),
            SizedBox(
              height: 20,
            )
          ])),
    );
    //   drawer: Drawer(
    //     child: Column(
    //       children: [
    //         UserAccountsDrawerHeader(
    //           accountName: Text(username ?? ''),
    //           accountEmail: Text('$username@example.com'),
    //           currentAccountPicture: CircleAvatar(
    //             child: Text(username != null ? username![0] : 'U'),
    //           ),
    //         ),
    //         ListTile(
    //           leading: Icon(Icons.logout),
    //           title: Text("Logout"),
    //           onTap: () => logout(context),
    //         ),
    //       ],
    //     ),
    //   ),
    // body:
    // Center(
    //   child: Text("Welcome, $EmailAuthCredential!",
    //       style: TextStyle(fontSize: 24)),
    // );
  }
}
