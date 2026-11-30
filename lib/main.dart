import 'package:flutter/material.dart';
import 'onboarding.dart';

void main() => runApp(const MelhikApp());

class MelhikApp extends StatelessWidget {
  const MelhikApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'መልሕቅ|MELHIK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        useMaterial3: true,
      ),
      home: const OnboardingPage(),
    );
  }
}
// END_MAIN
