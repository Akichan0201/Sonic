import 'package:flutter_test/flutter_test.dart';
import 'package:sonic/features/fretboard/domain/fretboard_engine.dart';
import 'package:sonic/features/fretboard/domain/scale_engine.dart';

void main() {
  final fretboardEngine = FretboardEngine();
  final scaleEngine = ScaleEngine();
  final board = fretboardEngine.generateFretboard();

  group('ScaleEngine Tests', () {
    test('getScaleNotes should return correct indices for C Major', () {
      // C is 0
      final notes = scaleEngine.getScaleNotes(0, 'major');
      expect(notes, [0, 2, 4, 5, 7, 9, 11]);
    });

    test('getScaleNotes should return correct indices for A Minor', () {
      // A is 9
      final notes = scaleEngine.getScaleNotes(9, 'minor');
      // [9, 11, 12%12=0, 14%12=2, 16%12=4, 17%12=5, 19%12=7]
      expect(notes, [9, 11, 0, 2, 4, 5, 7]);
    });

    test('getScaleFrets should filter correctly for C Major', () {
      final scaleFrets = scaleEngine.getScaleFrets(board, 0, 'major');
      
      // Low E (string 6) open is index 4
      // In C Major: [0, 2, 4, 5, 7, 9, 11]
      // E (4) is in C Major.
      final lowEExists = scaleFrets.any((f) => f.string == 6 && f.fret == 0 && f.note == 'E');
      expect(lowEExists, true);

      // Low E 1st fret (F, index 5) is in C Major.
      final fExists = scaleFrets.any((f) => f.string == 6 && f.fret == 1 && f.note == 'F');
      expect(fExists, true);

      // Low E 2nd fret (F#, index 6) is NOT in C Major.
      final fSharpExists = scaleFrets.any((f) => f.string == 6 && f.fret == 2);
      expect(fSharpExists, false);
    });

    test('getRootFrets should find all C notes', () {
      final roots = scaleEngine.getRootFrets(board, 0);
      
      // On string 6, C is at 8th fret
      expect(roots.any((f) => f.string == 6 && f.fret == 8), true);
      // On string 5, C is at 3rd fret
      expect(roots.any((f) => f.string == 5 && f.fret == 3), true);
    });
  });
}
