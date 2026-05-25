import 'package:flutter/material.dart';
import 'animated_screens/06_breathing_splash/breathing_splash_screen.dart';

void main() {
  runApp(const BreathingApp());
}

class BreathingApp extends StatelessWidget {
  const BreathingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Breathing Splash',
      debugShowCheckedModeBanner: false,
      home: BreathingSplashScreen(),
    );
  }
}
