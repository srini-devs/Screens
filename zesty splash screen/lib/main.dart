import 'package:flutter/material.dart';
import 'animated_screens/05_zesty_splash/zesty_splash_screen.dart';

void main() {
  runApp(const ZestyApp());
}

class ZestyApp extends StatelessWidget {
  const ZestyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Zesty Splash',
      debugShowCheckedModeBanner: false,
      home: ZestySplashScreen(),
    );
  }
}
