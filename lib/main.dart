import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/pixel_tracker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PixelTracker.trackFirstInstall();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Full Device Monitoring Pro',
      theme: ThemeData.dark(),
      home: const SplashScreen(),
    );
  }
}