import 'package:flutter/material.dart';

import 'duolingo splash screen/duolingo_splash_screen.dart';
import 'pinterest splash screen/pinterest_splash_screen.dart';
import 'netflix splash screen/netflix_splash_screen.dart';
import 'spotify splash screen/spotify_splash_screen.dart';
import 'zesty splash screen/zesty_splash_screen.dart';
import 'breathing splash screen/breathing_splash_screen.dart';
import 'superlist splash screen/superlist_splash_screen.dart';
import 'pinterest loading screen/pinterest_loading_screen.dart';

class IndexScreen extends StatelessWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        title: const Text(
          '🎬 Animation Screens',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16, bottom: 12),
            child: Text(
              'Vamsi · 8 Screens',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: const [
                _ScreenCard(
                  name: 'Duolingo Splash',
                  emoji: '🦉',
                  gradientColors: [Color(0xFF58CC02), Color(0xFF3A8A00)],
                  screen: DuolingoSplashScreen(),
                ),
                _ScreenCard(
                  name: 'Pinterest Splash',
                  emoji: '📌',
                  gradientColors: [Color(0xFFE60023), Color(0xFF9A0000)],
                  screen: PinterestSplashScreen(),
                ),
                _ScreenCard(
                  name: 'Netflix Splash',
                  emoji: '🎬',
                  gradientColors: [Color(0xFFE50914), Color(0xFF000000)],
                  screen: NetflixSplashScreen(),
                ),
                _ScreenCard(
                  name: 'Spotify Splash',
                  emoji: '🎵',
                  gradientColors: [Color(0xFF1DB954), Color(0xFF0A3D1F)],
                  screen: SpotifySplashScreen(),
                ),
                _ScreenCard(
                  name: 'Zesty Splash',
                  emoji: '⚡',
                  gradientColors: [Color(0xFFFF6B35), Color(0xFFFF0099)],
                  screen: ZestySplashScreen(),
                ),
                _ScreenCard(
                  name: 'Breathing Splash',
                  emoji: '💨',
                  gradientColors: [Color(0xFF6C63FF), Color(0xFF3B3A8F)],
                  screen: BreathingSplashScreen(),
                ),
                _ScreenCard(
                  name: 'Superlist Splash',
                  emoji: '✅',
                  gradientColors: [Color(0xFF000000), Color(0xFF2D2D2D)],
                  screen: SuperlistSplashScreen(),
                ),
                _ScreenCard(
                  name: 'Pinterest Loading',
                  emoji: '⏳',
                  gradientColors: [Color(0xFFE60023), Color(0xFFFF6B81)],
                  screen: PinterestLoadingScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenCard extends StatelessWidget {
  final String name;
  final String emoji;
  final List<Color> gradientColors;
  final Widget screen;

  const _ScreenCard({
    required this.name,
    required this.emoji,
    required this.gradientColors,
    required this.screen,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      elevation: 6,
      shadowColor: gradientColors.first.withValues(alpha: 0.4),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 10),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
