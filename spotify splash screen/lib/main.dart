import 'package:flutter/material.dart';
import 'animated_screens/05_spotify_splash/spotify_splash_screen.dart';

void main() {
  runApp(const SpotifyApp());
}

class SpotifyApp extends StatelessWidget {
  const SpotifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Spotify Splash',
      debugShowCheckedModeBanner: false,
      home: SpotifySplashScreen(),
    );
  }
}
