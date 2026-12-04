import 'package:flutter/material.dart';
import 'store.dart';
import 'home.dart';

void main() {
  runApp(const MelhikSaccoApp());
}

class MelhikSaccoApp extends StatelessWidget {
  const MelhikSaccoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Melhik SACCO',
          theme: ThemeData(
            primarySwatch: Colors.teal,
            fontFamily: 'NotoSansEthiopic', // ወይም 'Addis' ፎንት
            textTheme: const TextTheme(
              bodyLarge: TextStyle(fontSize: 12.0, height: 1.5, letterSpacing: 0.2),
              bodyMedium: TextStyle(fontSize: 12.0, height: 1.5, letterSpacing: 0.2),
              bodySmall: TextStyle(fontSize: 11.0, height: 1.5),
              titleMedium: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, height: 1.5),
              titleLarge: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, height: 1.5),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12), // Paragraph & Card Spacing
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
