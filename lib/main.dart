import 'package:flutter/material.dart';
import 'main_scaffold.dart';

void main() {
  runApp(const RippleApp());
}

class RippleApp extends StatelessWidget {
  const RippleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ripple',

      theme: ThemeData(
        primaryColor: const Color(0xFF6AB8DD),
        scaffoldBackgroundColor: const Color(0xFF6AB8DD),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6AB8DD),
        ),
        useMaterial3: true,
      ),

      home: const MainScaffold(),
    );
  }
}
