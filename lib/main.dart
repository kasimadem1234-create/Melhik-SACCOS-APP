import 'package:flutter/material.dart';
import 'login.dart';

void main() => runApp(const MelhikApp());

class MelhikApp extends StatefulWidget {
  const MelhikApp({super.key});
  @override
  State<MelhikApp> createState() => _MelhikAppState();
}

class _MelhikAppState extends State<MelhikApp> {
  bool am = true;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'መልሕቅ SACCO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        useMaterial3: true,
      ),
      home: LoginPage(am: am, onLang: () => setState(() => am = !am)),
    );
  }
}
