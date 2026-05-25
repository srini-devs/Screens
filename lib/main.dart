import 'package:flutter/material.dart';
import 'index_screen.dart';

void main() => runApp(const AnimationScreensApp());

class AnimationScreensApp extends StatelessWidget {
  const AnimationScreensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Animation Screens',
      debugShowCheckedModeBanner: false,
      home: IndexScreen(),
    );
  }
}
