// ignore_for_file: unused_label

import 'package:android_app/screens/expand_screen.dart';
import 'package:flutter/material.dart';

class ResponsiveScreen extends StatelessWidget {
  const ResponsiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //  media query data
    final media = MediaQuery.of(context);
    final orientation = media.orientation;
    final width = media.size.width;
    final height = media.size.height;
    final aspectRatio = media.size.aspectRatio;

    // Background  changes orientation
    final bgColor = orientation == Orientation.portrait
        ? Colors.lightBlue[100]
        : Colors.greenAccent[100];

    return Scaffold(
      appBar: AppBar(
        title: Text("Responsive Screen",
            style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: const Color.fromARGB(255, 94, 83, 119),
      ),
      drawer: Drawer(
          child: ListView(children: [
        DrawerHeader(
          decoration: BoxDecoration(color: const Color.fromARGB(255, 0, 0, 0)),
          child: Text(
            'Menu',
            style: TextStyle(fontSize: 24, color: Colors.indigo),
          ),
        ),
        ListTile(
          leading: Icon(Icons.expand),
          title: Text('Expand & Flexible'),
          onTap: () {
            bgColor:
            Colors.brown;
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => ExpandScreen()));
          },
        ),
      ])),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: bgColor,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.phone_iphone, size: 100, color: Colors.black54),
            const SizedBox(height: 20),
            Text(
              'Orientation: ${orientation == Orientation.portrait ? 'Portrait' : 'Landscape'}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Width: ${width.toStringAsFixed(2)} px',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Height: ${height.toStringAsFixed(2)} px',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Aspect Ratio: ${aspectRatio.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
