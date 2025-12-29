# SONIC — System Specification V2+

**Product:** Guitar-first music understanding app  
**Instrument Scope:** Guitar (Standard Tuning only)  
**Philosophy:** Deterministic → Visual → Audible → Meaning  
**Target User:** Autodidact guitarists (1–5 years experience)

---

## 0. PRODUCT CONTRACT (LOCKED)

SONIC is NOT:
- a guitar lesson app
- a theory-first app
- a gamified practice app

SONIC exists to force understanding by constraint.

The system exposes the fretboard as:
- a logical system
- a visual system
- an audible system

Any feature that explains before showing,
or memorizes before recognizing,
**violates this contract and is forbidden.**

---

## 1. PLATFORM & EXECUTION CONSTRAINTS

- Platform: Mobile-first (Android priority)
- Mode: Offline-first
- Accounts: None
- Cloud / Sync: None
- Social: None
- Instrument switching: Disabled (V1–V2)

---

## 2. ARCHITECTURE OVERVIEW

Clean separation. No leaks.

App
├── Core Engine
│ └── Fretboard Engine (Module 1)
├── Logic Engine
│ └── Scale Logic (Module 2)
├── Audio Engine
│ └── Pitch Mapping (Module 3)
├── Global State
├── UI Layer
└── Content Layer


Only Core, Logic, and Audio Engines may compute musical truth.

---

## 3. SYSTEM RESPONSIBILITY SPLIT

| Layer | Allowed | Forbidden |
|-----|--------|----------|
| Core Engine | Note position | UI, audio |
| Logic Engine | Filtering, intervals | Sound |
| Audio Engine | Pitch playback | Theory |
| UI | Rendering | Computation |
| Content | Language | State logic |

Any violation = architectural failure.

---

# MODULE 1 — FRETBOARD ENGINE (LOCKED)

## 4. PURPOSE

Single source of truth for all note positions on guitar.

Every future feature MUST derive from this module.

---

## 5. MUSICAL CONSTANTS

### 5.1 Chromatic Notes

```json
{
  "CHROMATIC_NOTES": ["C","C#","D","D#","E","F","F#","G","G#","A","A#","B"]
}

Indexed 0–11

Enharmonic equivalents excluded

5.2 Guitar Strings (Standard Tuning)
{
  "STRINGS": [
    { "string": 6, "openNote": "E" },
    { "string": 5, "openNote": "A" },
    { "string": 4, "openNote": "D" },
    { "string": 3, "openNote": "G" },
    { "string": 2, "openNote": "B" },
    { "string": 1, "openNote": "E" }
  ]
}


String numbering follows guitarist mental models.

6. CORE DATA UNIT — FretCell
{
  "string": 6,
  "fret": 3,
  "note": "G",
  "noteIndex": 7,
  "octave": 2
}


Rules:

Immutable

No optional fields

No UI state

7. FRETBOARD GENERATION LOGIC

Rules:

Open string note = starting index

Each fret increments index by +1

Wrap modulo 12

Octave increments on B → C

Output:

{
  "fretboard": {
    "6": [FretCell],
    "5": [FretCell],
    "4": [FretCell],
    "3": [FretCell],
    "2": [FretCell],
    "1": [FretCell]
  }
}


Recommended fret range: 0–15.

8. MODULE 1 API

getFretboard()

getNoteAt(string, fret)

getAllNotes()

Read-only. No mutation.

9. MODULE 1 EXIT CRITERIA

Deterministic output

No UI computes notes

Audio can derive pitch from octave

Scale logic can operate via noteIndex only

MODULE 2 — SCALE LOGIC (LOCKED)

Depends on: Module 1 only

10. PURPOSE

Filter the fretboard by tonal context.

Scale is a filter, not a shape.

11. SCALE FORMULAS
{
  "major":      [0,2,4,5,7,9,11],
  "minor":      [0,2,3,5,7,8,10],
  "pentatonic": [0,3,5,7,10],
  "blues":      [0,3,5,6,7,10]
}


No octave logic here.

12. INPUT CONTRACT
{
  "rootNoteIndex": 0,
  "scaleType": "major",
  "fretboard": [FretCell]
}


Forbidden:

UI state

string/fret heuristics

practice mode context

13. OUTPUT CONTRACT
{
  "scaleNotes": [0,2,4,5,7,9,11],
  "matchedFrets": [FretCell],
  "rootFrets": [FretCell]
}


Ordering preserves physical fretboard layout.

14. COMPUTATION RULES

Resolve scale formula

(root + interval) % 12

Traverse fretboard

Match by noteIndex

No randomness. No memory of previous calls.

15. MODULE 2 API

getScaleNotes(rootNoteIndex, scaleType)

getScaleFrets(fretboard, rootNoteIndex, scaleType)

getRootFrets(fretboard, rootNoteIndex)

16. MODULE 2 EXIT CRITERIA

Same input → same output

UI highlights only returned frets

Practice mode reuses logic unchanged

MODULE 3 — AUDIO ENGINE (LOCKED)

Depends on: Module 1 only
Does NOT depend on Module 2

17. PURPOSE

Convert FretCell into audible pitch.

No theory. No scale awareness.

18. CORE PRINCIPLE

Sound follows position — not intention.

If two FretCells are identical, they must sound identical.

19. AUDIO INPUT CONTRACT
{
  "noteIndex": 7,
  "octave": 2
}


Forbidden:

string number

scale context

UI mode

20. AUDIO OUTPUT CONTRACT
{
  "frequency": 98.00
}


or

{
  "sampleId": "G2"
}


Implementation choice is internal.

21. FREQUENCY MAPPING RULE

If frequency-based:

A4 = 440Hz
Semitone ratio = 2^(1/12)


Frequency must be mathematically derived — not guessed.

22. AUDIO ENGINE API

playFretCell(FretCell)

stop()

No batch logic. No sequence logic.

23. MODULE 3 EXIT CRITERIA

Every FretCell produces sound

Same cell → same pitch

No scale logic involved

UI never computes frequency

GLOBAL STATE (MINIMAL)
{
  "instrument": "guitar",
  "currentKey": "C",
  "currentScale": "major",
  "exploreTouched": false,
  "activeMode": "home"
}


No progress tracking. No scoring.

PAGE FLOW (LOCKED)
Splash
└── Instrument Lock
    └── Fretboard Home
        ├── Explore (mode)
        ├── Understand (mode)
        └── Practice (mode)


Explore unlocks Understand.
Practice is optional.

