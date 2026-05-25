import 'package:flutter/material.dart';
import 'animated_screens/08_pinterest_loading/pinterest_loading_screen.dart';

void main() => runApp(const PinterestApp());

class PinterestApp extends StatelessWidget {
  const PinterestApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Pinterest Loading',
      debugShowCheckedModeBanner: false,
      home: PinterestLoadingScreen(),
    );
  }
}
