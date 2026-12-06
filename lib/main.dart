import 'package:flutter/material.dart';
import 'store.dart';
import 'widgets.dart';
import 'onboarding.dart';
import 'home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStore.instance.init();
  runApp(const BiruhTesfaApp());
}

class BiruhTesfaApp extends StatelessWidget {
  const BiruhTesfaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ብሩህ ተስፋ SACCO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkNavyTheme,
      home: AnimatedBuilder(
        animation: AppStore.instance,
        builder: (context, _) {
          final store = AppStore.instance;
          if (!store.hasSeenOnboarding) {
            return const OnboardingScreen();
          }
          if (store.currentMember != null || store.isAdminLoggedIn) {
            return const MainDashboardScreen();
          }
          return const LoginPortalScreen();
        },
      ),
    );
  }
}
