# SONIC (Sound-Based Cognitive Training)

A minimalist, sound-first Android application designed for musical cognitive training. SONIC follows the principles of intentional listening, focusing on sensory perception before intellectual explanation.

## Core Features
- **Distance Training**: Measure sensory distance from a reference tone.
- **Direction Training**: Recognize pitch ascent/descent vectors.
- **Tension/Stability**: Identify resolution points and tonal stability.
- **Progress Tracking**: Local-first mastery visualization (Emerging, Inconsistent, Stable).
- **Metacognitive Reflections**: Post-session logs to reinforce self-taught awareness.
- **Adaptive Difficulty**: Exercises scale in resolution based on user mastery.

## Tech Stack
- **Framework**: Flutter
- **State Management**: Riverpod (Reactive MVVM)
- **Database**: Drift (SQLite) for local-first persistence.
- **Audio**: `just_audio` with in-memory WAV generation for zero-latency.
- **Architecture**: Clean Architecture (Data, Domain, Presentation).

## Architecture
SONIC uses a Reactive MVVM pattern:
- **Presentation**: UI screens (Flutter) and ViewModels (Riverpod StateNotifiers).
- **Domain**: Pure logic, Entities, and Evaluators.
- **Data**: Repositories and local database (Drift).

## Getting Started
1. Ensure Flutter is installed.
2. Run `flutter pub get`.
3. Generate Drift code: `dart run build_runner build`.
4. Run: `flutter run`.
