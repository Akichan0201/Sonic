import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';

enum AppMode { explore, understand, practice }

class AppState {
  final String instrument;
  final int currentKeyIndex; // 0-11
  final String currentScale; // major, minor, etc.
  final bool exploreTouched;
  final AppMode activeMode;
  final FretCell? lastTappedCell;

  AppState({
    this.instrument = 'guitar',
    this.currentKeyIndex = 0, // C
    this.currentScale = 'major',
    this.exploreTouched = false,
    this.activeMode = AppMode.explore,
    this.lastTappedCell,
  });

  AppState copyWith({
    String? instrument,
    int? currentKeyIndex,
    String? currentScale,
    bool? exploreTouched,
    AppMode? activeMode,
    FretCell? lastTappedCell,
  }) {
    return AppState(
      instrument: instrument ?? this.instrument,
      currentKeyIndex: currentKeyIndex ?? this.currentKeyIndex,
      currentScale: currentScale ?? this.currentScale,
      exploreTouched: exploreTouched ?? this.exploreTouched,
      activeMode: activeMode ?? this.activeMode,
      lastTappedCell: lastTappedCell ?? this.lastTappedCell,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instrument': instrument,
      'currentKey': FretboardConstants.chromaticNotes[currentKeyIndex],
      'currentScale': currentScale,
      'exploreTouched': exploreTouched,
      'activeMode': activeMode.name,
      'lastTapped': lastTappedCell?.toString(),
    };
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(AppState());

  void setKey(int keyIndex) {
    state = state.copyWith(currentKeyIndex: keyIndex, exploreTouched: true);
  }

  void setScale(String scaleType) {
    state = state.copyWith(currentScale: scaleType, exploreTouched: true);
  }

  void setMode(AppMode mode) {
    state = state.copyWith(activeMode: mode);
  }

  void setTappedCell(FretCell? cell) {
    state = state.copyWith(lastTappedCell: cell);
    // Clear after a delay for visual pulse
    Future.delayed(const Duration(milliseconds: 300), () {
      if (state.lastTappedCell == cell) {
        state = state.copyWith(lastTappedCell: null);
      }
    });
  }

  void touchExplore() {
    if (!state.exploreTouched) {
      state = state.copyWith(exploreTouched: true);
    }
  }
}

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});
