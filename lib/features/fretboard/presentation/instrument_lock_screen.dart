import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/state/app_state.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/fretboard/presentation/fretboard_home_screen.dart';

class InstrumentLockScreen extends ConsumerStatefulWidget {
  const InstrumentLockScreen({super.key});

  @override
  ConsumerState<InstrumentLockScreen> createState() => _InstrumentLockScreenState();
}

class _InstrumentLockScreenState extends ConsumerState<InstrumentLockScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SonicUI.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              // Heading with Style
              Text('SELECT', style: SonicUI.label.copyWith(letterSpacing: 8)),
              Text('INSTRUMENT', style: SonicUI.h1.copyWith(fontSize: 44, height: 1.1)),
              const SizedBox(height: 12),
              Text(
                'Focus on one instrument to build fundamental kognisi.',
                style: SonicUI.body.copyWith(color: SonicUI.muted, fontSize: 14),
              ),
              const SizedBox(height: 48),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _instrumentCard(
                      'GUITAR',
                      'STANDARD TUNING (EADGBE)',
                      Icons.music_note_outlined,
                      true,
                    ),
                    const SizedBox(height: 16),
                    _instrumentCard(
                      'PIANO',
                      'V3 RELEASE — COMING SOON',
                      Icons.piano_outlined,
                      false,
                    ),
                    const SizedBox(height: 16),
                    _instrumentCard(
                      'BASS',
                      'V3 RELEASE — COMING SOON',
                      Icons.music_video_outlined,
                      false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _instrumentCard(String title, String subtitle, IconData icon, bool enabled) {
    return GestureDetector(
      onTap: enabled ? () {
        ref.read(appStateProvider.notifier).touchExplore(); 
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FretboardHomeScreen()),
        );
      } : null,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: enabled ? SonicUI.surface : SonicUI.background,
          borderRadius: BorderRadius.circular(SonicUI.radius),
          border: Border.all(
            color: enabled ? SonicUI.primary.withOpacity(0.5) : SonicUI.disabled,
            width: 1,
          ),
          boxShadow: enabled ? SonicUI.glow(SonicUI.primary.withOpacity(0.1)) : null,
        ),
        child: Row(
          children: [
            // Icon with Gradient if enabled
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: enabled ? SonicUI.primaryGradient : null,
                color: enabled ? null : SonicUI.disabled,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon, 
                color: enabled ? Colors.black : SonicUI.muted,
                size: 28,
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SonicUI.h1.copyWith(
                      fontSize: 18, 
                      color: enabled ? Colors.white : SonicUI.muted,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: SonicUI.mono.copyWith(
                      color: enabled ? SonicUI.primary : SonicUI.muted.withOpacity(0.5),
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            if (enabled) 
              const Icon(Icons.arrow_forward_ios_rounded, color: SonicUI.primary, size: 16)
            else
              Text('LOCKED', style: SonicUI.label.copyWith(fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
