# SONIC — Implementation To-Do List

This checklist follows the refined system design and focuses on a "sound-first" mobile experience.

---

## Phase 1: Foundation & Project Setup
*Goal: Establish the technical environment and folder structure.*

- [ ] Initialize Flutter Project (`minSdkVersion: 30`, `targetSdkVersion: 35`).
- [ ] Configure `pubspec.yaml` with core dependencies:
  - State: `flutter_riverpod`, `riverpod_annotation`
  - Data: `drift`, `sqlite3_flutter_libs`, `path_provider`
  - Audio: `just_audio`
  - Testing: `flutter_test`, `riverpod_test`
- [ ] Create Folder Structure (Clean Architecture):
  - `lib/core/` (Theme, Utils, Audio Engine)
  - `lib/features/training/` (Domain, Data, Presentation)
  - `lib/features/progress/` (Stats, Reflections)
- [ ] Implement Dark Theme System (`#0A0A0A` background) and *Inter* font integration.

---

## Phase 2: Core Audio Engine (High Priority)
*Goal: Ensure low-latency pitch generation and playback.*

- [ ] Implement `AudioGenerator`: Logic to create sine/harmonic WAV buffers in memory.
- [ ] Implement `SonicAudioService`:
  - Wrapper for `just_audio`.
  - Handle "Pitch Distance" logic (playing two tones sequentially).
  - Implement Audio Focus management (pausing for calls/system sounds).
- [ ] **Verification:** Manual test of 10Hz vs 500Hz tones for clarity and zero-latency trigger.

---

## Phase 3: Data & Domain Layer
*Goal: Logic first, UI second.*

- [ ] Define Drift Database Schema (`sonic_database.dart`):
  - Modules, Skills, SessionLogs, and Reflections tables.
- [ ] Define Domain Entities & Repositories:
  - `Module`, `Exercise`, `SessionResult`.
- [ ] Implement `TrainingRepository`: Fetching module data and saving logs.
- [ ] Write Unit Tests for `AdaptiveDifficulty` logic.

---

## Phase 4: UI & State Management
*Goal: Build the "Silent" interface.*

- [ ] Implement `ModuleSelectorScreen`: Minimalist list of Module 0, 1, 2.
- [ ] Implement `TrainingScreen` (Core):
  - Audio play/replay state.
  - Large button input (A/B or Up/Down).
  - Subtle progress indicator (no flashy animations).
- [ ] Implement `FeedbackScreen`: Text-based factual insights.
- [ ] Implement `ReflectionScreen`: Small text input + exit action.

---

## Phase 5: Content - Module 0 (Distance)
*Goal: Build the first MVP learning experience.*

- [ ] Implement logic for `DistanceExercise`:
  - Generate reference tone (e.g., 440Hz).
  - Generate target tone (near vs far).
- [ ] Implement evaluation logic: Compare user input with actual Hz distance.
- [ ] Implement "Adaptive" loop: If correct, decrease distance; if fail, increase distance.

---

## Phase 6: Polish & Performance
*Goal: Final refinements for Android 11+.*

- [ ] Optimization for high-refresh-rate displays.
- [ ] Implement Haptic feedback for "System Error" (e.g., audio permission denied).
- [ ] Final audit of "Dopamine" elements: Remove unnecessary toasts, snackbars, or reward sounds.
- [ ] Local-first verify: Ensure app works perfectly without an internet connection.
