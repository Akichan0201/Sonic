import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/core/state/app_state.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';
import 'package:sonic/features/audio/domain/audio_engine.dart';
import 'package:sonic/features/fretboard/domain/content_engine.dart';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';
import 'package:sonic/features/fretboard/domain/fretboard_engine.dart';
import 'package:sonic/features/fretboard/domain/scale_engine.dart';
import 'package:sonic/features/fretboard/presentation/widgets/fretboard_painter.dart';
import 'package:sonic/features/fretboard/presentation/widgets/sonic_glass_panel.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:sonic/core/state/time_state.dart';
import 'package:sonic/features/fretboard/domain/note_event.dart';
import 'package:sonic/core/state/practice_state.dart';
import 'package:sonic/features/fretboard/presentation/widgets/feedback_painter.dart';
import 'package:sonic/features/fretboard/presentation/widgets/note_painter.dart';

class FretboardHomeScreen extends ConsumerStatefulWidget {
  const FretboardHomeScreen({super.key});

  @override
  ConsumerState<FretboardHomeScreen> createState() => _FretboardHomeScreenState();
}

class _FretboardHomeScreenState extends ConsumerState<FretboardHomeScreen> with SingleTickerProviderStateMixin {
  final fretboardEngine = FretboardEngine();
  final scaleEngine = ScaleEngine();
  final audioEngine = AudioEngine();
  final contentEngine = ContentEngine();
  
  late final Map<int, List<FretCell>> board;
  late AnimationController _fadeController;

  // Mock Note Events for Practice Mode
  final List<NoteEvent> _practiceNotes = [
    NoteEvent(id: '1', stringIndex: 6, fretIndex: 0, startTime: 2.0),
    NoteEvent(id: '2', stringIndex: 6, fretIndex: 3, startTime: 3.5),
    NoteEvent(id: '3', stringIndex: 5, fretIndex: 0, startTime: 5.0),
    NoteEvent(id: '4', stringIndex: 5, fretIndex: 3, startTime: 6.5),
    NoteEvent(id: '5', stringIndex: 4, fretIndex: 2, startTime: 8.0),
  ];

  @override
  void initState() {
    super.initState();
    // Force Landscape for Instrument Feel
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    board = fretboardEngine.generateFretboard();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _fadeController.dispose();
    super.dispose();
  }

  void _handleTap(
    TapDownDetails details, 
    Size size, 
    AppState state, 
    AppStateNotifier notifier,
    PracticeNotifier practiceNotifier,
    double currentTime
  ) {
    final double fretWidth = size.width / 16;
    final double stringHeight = size.height / 7;
    
    final int fret = (details.localPosition.dx / fretWidth).floor();
    final int string = (details.localPosition.dy / stringHeight).floor();
    
    if (string >= 1 && string <= 6 && fret >= 0 && fret <= 15) {
      final cell = board[string]![fret];
      
      if (state.activeMode == AppMode.practice) {
        practiceNotifier.evaluateTap(currentTime, string, _practiceNotes);
      } else {
        notifier.touchExplore();
        notifier.setTappedCell(cell);
      }
      
      audioEngine.playFretCell(cell);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    
    final timeState = ref.watch(timeProvider);
    final timeNotifier = ref.read(timeProvider.notifier);
    final practiceState = ref.watch(practiceProvider);
    final practiceNotifier = ref.read(practiceProvider.notifier);

    if (state.activeMode == AppMode.practice && !timeState.isRunning) {
      WidgetsBinding.instance.addPostFrameCallback((_) => timeNotifier.start());
    } else if (state.activeMode != AppMode.practice && timeState.isRunning) {
      WidgetsBinding.instance.addPostFrameCallback((_) => timeNotifier.stop());
    }

    final scaleNotes = scaleEngine.getScaleNotes(state.currentKeyIndex, state.currentScale);
    final highlightIndices = Set<int>.from(scaleNotes);

    return Scaffold(
      backgroundColor: SonicUI.background,
      body: Row(
        children: [
          // 1. ASIDE: Sidebar Rail (Fixed Width)
          Container(
            width: 80,
            decoration: const BoxDecoration(
              color: SonicUI.surface,
              border: Border(right: BorderSide(color: SonicUI.disabled, width: 0.5)),
            ),
            child: _buildSidebarRail(state, notifier),
          ),
          
          // 2. MAIN: Header + Content
          Expanded(
            child: Column(
              children: [
                // HEADER: Glass/Blur
                _buildHeader(state, notifier),
                
                // CONTENT AREA
                Expanded(
                  child: Stack(
                    children: [
                      _buildMainCanvas(state, notifier, practiceNotifier, practiceState, timeState, highlightIndices),
                      
                      // Understand/Practice Panels (Glass enabled)
                      if (state.activeMode == AppMode.understand)
                        Align(
                          alignment: Alignment.centerRight,
                          child: _buildSidePanel(
                            title: 'UNDERSTAND',
                            child: _buildUnderstandContent(state),
                          ),
                        ),
                      
                      if (state.activeMode == AppMode.practice)
                        Align(
                          alignment: Alignment.centerRight,
                          child: _buildSidePanel(
                            title: 'PRACTICE',
                            child: _buildPracticeContent(state),
                          ),
                        ),

                      if (state.activeMode == AppMode.understand && !state.exploreTouched)
                        _buildLockedOverlay(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // 3. RIGHT PANEL: Key Selection (Refined)
          Container(
            width: 120,
            decoration: const BoxDecoration(
              color: Color(0xFF121214), // Muted dark
              border: Border(left: BorderSide(color: SonicUI.disabled, width: 0.5)),
            ),
            child: _buildRightSelector(state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppState state, AppStateNotifier notifier) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: SonicUI.surface.withOpacity(0.5),
            border: const Border(bottom: BorderSide(color: SonicUI.disabled, width: 0.5)),
          ),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => SonicUI.primaryGradient.createShader(bounds),
                child: Text('SONIC', style: SonicUI.h1.copyWith(fontSize: 18, letterSpacing: 4)),
              ),
              const Spacer(),
              Text(
                '${FretboardConstants.chromaticNotes[state.currentKeyIndex]} ${state.currentScale.toUpperCase()}',
                style: SonicUI.mono.copyWith(color: SonicUI.primary, fontSize: 12),
              ),
              const SizedBox(width: 24),
              _buildModeIndicator(state.activeMode),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeIndicator(AppMode mode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: SonicUI.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SonicUI.primary.withOpacity(0.3)),
      ),
      child: Text(
        mode.name.toUpperCase(),
        style: SonicUI.label.copyWith(color: SonicUI.primary, fontSize: 10),
      ),
    );
  }

  Widget _buildSidebarRail(AppState state, AppStateNotifier notifier) {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.blur_on_rounded, color: SonicUI.primary, size: 32),
        const Spacer(),
        _railItem(Icons.explore_outlined, AppMode.explore, state.activeMode, () => notifier.setMode(AppMode.explore)),
        _railItem(Icons.lightbulb_outline_rounded, AppMode.understand, state.activeMode, () => notifier.setMode(AppMode.understand)),
        _railItem(Icons.fitness_center_rounded, AppMode.practice, state.activeMode, () => notifier.setMode(AppMode.practice)),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _railItem(IconData icon, AppMode mode, AppMode activeMode, VoidCallback onTap) {
    final bool active = mode == activeMode;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        width: double.infinity,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 4,
              height: active ? 32 : 0,
              decoration: BoxDecoration(
                gradient: active ? SonicUI.primaryGradient : null,
                borderRadius: const BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4)),
              ),
            ),
            Expanded(
              child: Icon(
                icon, 
                color: active ? SonicUI.primary : SonicUI.muted, 
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCanvas(AppState state, AppStateNotifier notifier, PracticeNotifier practiceNotifier, PracticeState practiceState, TimeState timeState, Set<int> highlightIndices) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 1400,
          height: 350,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) => _handleTap(
                  details, 
                  Size(constraints.maxWidth, constraints.maxHeight), 
                  state, 
                  notifier,
                  practiceNotifier,
                  timeState.currentTime,
                ),
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: FretboardPainter(
                        fretboard: board,
                        highlightedNoteIndices: state.activeMode == AppMode.explore ? highlightIndices : {},
                        rootNoteIndex: state.currentKeyIndex,
                        tappedCell: state.lastTappedCell,
                      ),
                    ),
                    if (state.activeMode == AppMode.practice)
                      CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: NotePainter(
                          notes: _practiceNotes,
                          currentTime: timeState.currentTime,
                        ),
                      ),
                    if (state.activeMode == AppMode.practice)
                      CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: FeedbackPainter(
                          feedbacks: practiceState.feedbacks,
                          currentTime: timeState.currentTime,
                        ),
                      ),
                  ],
                ),
              );
            }
          ),
        ),
      ),
    );
  }

  Widget _buildRightSelector(AppState state, AppStateNotifier notifier) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Text('KEY', style: SonicUI.label),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: 12,
            itemBuilder: (context, index) {
              final note = FretboardConstants.chromaticNotes[index];
              final isSelected = state.currentKeyIndex == index;
              return GestureDetector(
                onTap: () => notifier.setKey(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? SonicUI.primary.withOpacity(0.1) : Colors.transparent,
                    border: Border(left: BorderSide(color: isSelected ? SonicUI.primary : Colors.transparent, width: 2)),
                  ),
                  child: Center(
                    child: Text(
                      note,
                      style: SonicUI.mono.copyWith(
                        color: isSelected ? SonicUI.primary : SonicUI.muted,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(color: SonicUI.disabled, height: 1),
        _buildScaleSelector(state, notifier),
      ],
    );
  }

  Widget _buildScaleSelector(AppState state, AppStateNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: ScaleEngine.scaleFormulas.keys.map((scaleType) {
          final isSelected = state.currentScale == scaleType;
          return GestureDetector(
            onTap: () => notifier.setScale(scaleType),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                scaleType.toUpperCase(),
                style: SonicUI.label.copyWith(
                  color: isSelected ? SonicUI.primary : SonicUI.textMuted,
                  fontSize: 9,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSidePanel({required String title, required Widget child}) {
    return Container(
      width: 320,
      margin: const EdgeInsets.all(20),
      child: SonicGlassPanel(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: SonicUI.label.copyWith(color: SonicUI.primary)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildUnderstandContent(AppState state) {
    if (!state.exploreTouched) return const SizedBox.shrink();
    final content = contentEngine.getUnderstandContent(state.currentKeyIndex, state.currentScale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(content['feel']!, style: SonicUI.h1.copyWith(fontSize: 22)),
        const SizedBox(height: 12),
        Text(content['explanation']!, style: SonicUI.body.copyWith(fontSize: 14)),
        const SizedBox(height: 20),
        Text('USAGE', style: SonicUI.label),
        const SizedBox(height: 4),
        Text(content['usage']!, style: SonicUI.body.copyWith(fontSize: 13, color: SonicUI.textMuted)),
      ],
    );
  }

  Widget _buildPracticeContent(AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PRACTICE SESSION', style: SonicUI.h1.copyWith(fontSize: 22)),
        const SizedBox(height: 12),
        Text('Follow the note flow. Match your cognition with your fingers.', style: SonicUI.body.copyWith(fontSize: 14)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SonicUI.disabled,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: SonicUI.primary, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text('V3: Interactive Evaluation Enabled', style: SonicUI.label.copyWith(fontSize: 10))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLockedOverlay() {
    return Positioned.fill(
      child: Container(
        color: SonicUI.background.withOpacity(0.8),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, color: SonicUI.primary, size: 64),
              const SizedBox(height: 16),
              Text('EXPLORE FIRST', style: SonicUI.h1.copyWith(fontSize: 24)),
              const SizedBox(height: 8),
              Text('Play the fretboard to unlock theoretical context.', style: SonicUI.body.copyWith(color: SonicUI.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
