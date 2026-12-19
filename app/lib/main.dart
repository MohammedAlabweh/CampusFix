import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'widgets/glass.dart';

void main() => runApp(const CampusFixApp());

class CampusFixApp extends StatelessWidget {
  const CampusFixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: CF.tint, surface: CF.background),
        scaffoldBackgroundColor: Colors.transparent,
        platform: TargetPlatform.iOS, // iOS page transitions and scrolling everywhere
      ),
      home: const HomeScreen(),
    );
  }
}
