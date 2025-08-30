import 'package:flutter/material.dart';



class ExpandScreen extends StatelessWidget {
  const ExpandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Expanded & Flexible Responsive UI"),
        backgroundColor: Colors.grey,
        centerTitle: true,
      ),
      body: orientation == Orientation.portrait
          ? Column(
              children: [
                // Top 
                Expanded(
                  child: Container(
                    color: Colors.deepPurple[200],
                    child: const Center(
                      child: Text(
                        "Top  (Expanded)",
                        style: TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                // Bottom 
                Flexible(
                  flex: 1,
                  child: Container(
                    color: Colors.orange[300],
                    child: const Center(
                      child: Text(
                        "Bottom (Flexible)",
                        style: TextStyle(fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                // Left area 
                Flexible(
                  flex: 2,
                  child: Container(
                    color: Colors.cyan[300],
                    child: const Center(
                      child: Text(
                        "Left Area (Flexible)",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                // Right area 
                Expanded(
                  child: Container(
                    color: const Color.fromARGB(255, 255, 9, 91),
                    child: const Center(
                      child: Text(
                        "Right Area (Expanded)",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}