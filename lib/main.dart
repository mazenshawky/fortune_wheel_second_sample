import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const FortuneWheelApp());
}

class FortuneWheelApp extends StatelessWidget {
  const FortuneWheelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fortune Wheel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}
