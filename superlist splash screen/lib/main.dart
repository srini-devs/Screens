import 'package:flutter/material.dart';
import 'animated_screens/07_superlist_splash/superlist_splash_screen.dart';

void main() => runApp(const SuperlistApp());

class SuperlistApp extends StatelessWidget {
  const SuperlistApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Superlist Splash',
      debugShowCheckedModeBanner: false,
      home: SuperlistSplashScreen(),
    );
  }
}
