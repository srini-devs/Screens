import 'package:flutter/material.dart';
import 'animated_screens/04_netflix_splash/netflix_splash_screen.dart';

void main() {
  runApp(const NetflixSplashApp());
}

class NetflixSplashApp extends StatelessWidget {
  const NetflixSplashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Netflix Splash',
      debugShowCheckedModeBanner: false,
      home: NetflixSplashScreen(),
    );
  }
}
