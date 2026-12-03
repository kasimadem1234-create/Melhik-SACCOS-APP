import 'package:flutter/material.dart';
import 'onboarding.dart';

void main() => runApp(const MelhikApp());

class MelhikApp extends StatelessWidget {
  const MelhikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'መልሕቅ|MELHIK SACCO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F), brightness: Brightness.dark),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 12, height: 1.5, letterSpacing: 0.2),
          bodySmall: TextStyle(fontSize: 11.5, height: 1.5),
          titleMedium: TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.bold),
        ),
      ),
      home: const OnboardingPage(),
    );
  }
}
// END_MAIN
