import 'dart:math';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';

class AudioEngine {
  /// Frequency of A4 in Hz
  static const double a4Frequency = 440.0;
  
  /// MIDI index for A4
  static const int a4Midi = 69;

  /// Map note names to their offset from C within an octave
  static const Map<String, int> noteOffsets = {
    'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'E': 4, 'F': 5,
    'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'A#': 10, 'B': 11,
  };

  /// Calculates the frequency (Hz) for a given FretCell based on equal temperament.
  double getFrequency(FretCell cell) {
    final int noteOffset = noteOffsets[cell.note] ?? 0;
    
    // MIDI number = (Octave + 1) * 12 + noteOffset
    // For C0, octave=0, noteIndex=0 -> MIDI 12 (in standard MIDI)
    // Audio engine follows FretCell's octave definition.
    final int midiIndex = (cell.octave + 1) * 12 + noteOffset;
    
    // Formula: f = a4Frequency * 2 ^ ((midi - a4Midi) / 12)
    return a4Frequency * pow(2, (midiIndex - a4Midi) / 12.0);
  }

  /// Plays the note associated with the [cell].
  /// In V1/V2 execution, this might trigger a sample or an oscillator.
  void playFretCell(FretCell cell) {
    final frequency = getFrequency(cell);
    print('SONIC AUDIO: Playing ${cell.note}${cell.octave} at ${frequency.toStringAsFixed(2)} Hz');
    
    // TODO: Integrate actual sound synthesis library (just_audio, flutter_synth, etc.)
  }

  void stop() {
    print('SONIC AUDIO: Stopping all playback.');
  }
}
