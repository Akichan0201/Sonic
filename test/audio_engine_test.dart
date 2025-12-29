import 'package:flutter_test/flutter_test.dart';
import 'package:sonic/features/audio/domain/audio_engine.dart';
import 'package:sonic/features/fretboard/domain/fret_cell.dart';

void main() {
  final audioEngine = AudioEngine();

  group('AudioEngine Pitch Tests', () {
    test('A4 should be exactly 440Hz', () {
      final cell = FretCell(string: 1, fret: 5, note: 'A', noteIndex: 9, octave: 4);
      expect(audioEngine.getFrequency(cell), closeTo(440.0, 0.001));
    });

    test('C4 frequency should be correct (~261.63Hz)', () {
      final cell = FretCell(string: 2, fret: 1, note: 'C', noteIndex: 0, octave: 4);
      expect(audioEngine.getFrequency(cell), closeTo(261.63, 0.01));
    });

    test('Low E2 frequency should be correct (~82.41Hz)', () {
      final cell = FretCell(string: 6, fret: 0, note: 'E', noteIndex: 4, octave: 2);
      expect(audioEngine.getFrequency(cell), closeTo(82.41, 0.01));
    });
  });
}
