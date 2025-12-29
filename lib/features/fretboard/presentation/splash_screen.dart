import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/fretboard/presentation/instrument_lock_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SonicUI.background,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            // Header with Gradient
            ShaderMask(
              shaderCallback: (bounds) => SonicUI.primaryGradient.createShader(bounds),
              child: Text(
                'SONIC',
                style: SonicUI.h1.copyWith(
                  fontSize: 72,
                  letterSpacing: 8,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'RECOGNITION • LOGIC • PITCH',
              style: SonicUI.label.copyWith(letterSpacing: 4),
            ),
            const SizedBox(height: 48),
            Text(
              'Pernah main gitar tapi nggak yakin apa yang kamu mainkan?',
              textAlign: TextAlign.center,
              style: SonicUI.body.copyWith(color: SonicUI.muted),
            ),
            const Spacer(flex: 2),
            // CTA Button with Gradient & Glow
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const InstrumentLockScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 60),
                decoration: BoxDecoration(
                  gradient: SonicUI.primaryGradient,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: SonicUI.glow(SonicUI.primary),
                ),
                child: Text(
                  'MASUK',
                  style: SonicUI.mono.copyWith(
                    fontSize: 20, 
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
