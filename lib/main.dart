import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/theme/sonic_theme.dart';
import 'package:sonic/features/fretboard/presentation/splash_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SonicApp(),
    ),
  );
}



class SonicApp extends StatelessWidget {
  const SonicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SONIC',
      debugShowCheckedModeBanner: false,
      theme: SonicTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

