# SONIC — System Design (V2)

**Architecture:** Layered Deterministic Model  
**UI Style:** Modern Glassmorphism / Deep Dark Mode  
**Core Strategy:** Understanding through Constraint

---

## 1. System Responsibility Split

| Layer | Responsibility | Details |
|------|---------------|-----------|
| **Core Engine** | Musical Truth | Programmatic generation of fretboard, note indices, and pitch. |
| **Global State** | App Status | Management of `currentKey`, `currentScale`, and `exploreTouched` gate. |
| **Interaction Layer**| Action logic | Mapping user taps to state changes or audio triggers. |
| **UI Layer** | Rendering | Pure view components (Glassmorphism, FretboardWidget). |
| **Content Layer** | Education | Human-readable strings and contextual explanations. |

---

## 2. Global App State (V2)

State management using **Riverpod** is centralized and deterministic.

```json
{
  "instrument": "guitar",
  "currentKey": "C",
  "currentScale": "major",
  "exploreTouched": false,
  "activeMode": "explore"
}
```

### State Rules:
- `exploreTouched`: Flips to `true` on the first scale selection, playback, or note toggle.
- `Understand Mode`: Gated by `exploreTouched`. If `false`, the mode is blurred/locked.
- `Practice Mode`: Read-only access to fretboard and scale data. No state persistence.

---

## 3. Core Engine: Fretboard Module (Locked)

The `FretboardEngine` is the **Single Source of Truth**.

### FretCell Model
```dart
class FretCell {
  final int string;     // 1 to 6
  final int fret;       // 0 to 15
  final String note;    // e.g. "C#"
  final int noteIndex;  // 0 to 11
  final int octave;     // For audio playback
}
```

### Generation Logic
- **Programmatic:** Generated based on tuning modulo 12.
- **Immutable:** Cell objects cannot be modified after generation.
- **Cached:** The full 6x16 matrix is cached for the session.

---

## 4. UI/UX: Modern Glassmorphism

### Visual Design
- **Theme:** Dark AMOLED (`#050505`).
- **Surface:** Glassmorphism (Blur + Low Opacity White).
- **Interactive:** Glowing indicators for scale notes.

### Page Flow
1. **Splash:** High-resonance intro.
2. **Instrument Lock:** Focus on Guitar.
3. **Fretboard Home:** Single screen with mode-switching (Explore/Understand/Practice).

---

## 5. Implementation Roadmap (V2)

### Phase 1: Core & State (Current)
- [x] Fretboard Engine & Models.
- [ ] Centralized State Provider (Riverpod).
- [ ] Explore -> Understand gating logic.

### Phase 2: Refined UI
- [ ] SplashScreen & InstrumentLockScreen.
- [ ] Mode-switching UI in FretboardHome.
- [ ] Glassmorphism overlays for "Locked" modes.

### Phase 3: Audio & Content
- [ ] Integration with `just_audio`.
- [ ] Contextual explanations in Understand mode.
