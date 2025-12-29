import 'package:flutter_test/flutter_test.dart';
import 'package:sonic/features/fretboard/domain/fretboard_engine.dart';

void main() {
  group('FretboardEngine Tests', () {
    final engine = FretboardEngine(maxFrets: 15);

    test('Should generate correct notes for low E string', () {
      final eString = engine.generateFretboard()[6]!;
      
      expect(eString[0].note, 'E');
      expect(eString[0].octave, 2);
      
      expect(eString[1].note, 'F');
      expect(eString[1].octave, 2);
      
      expect(eString[8].note, 'C');
      expect(eString[8].octave, 3); // B -> C transition
      
      expect(eString[12].note, 'E');
      expect(eString[12].octave, 3);
    });

    test('Should generate mapping for all 6 strings', () {
      final board = engine.generateFretboard();
      expect(board.length, 6);
      expect(board.keys.toList(), containsAll([1, 2, 3, 4, 5, 6]));
    });

    test('getNoteAt should return deterministic cell', () {
      final cell = engine.getNoteAt(5, 3); // A string, 3rd fret -> C
      expect(cell.note, 'C');
      expect(cell.octave, 3);
    });
  });
}
