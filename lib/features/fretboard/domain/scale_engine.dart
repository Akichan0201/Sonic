import 'package:sonic/features/fretboard/domain/fret_cell.dart';

class ScaleEngine {
  static const Map<String, List<int>> scaleFormulas = {
    'major': [0, 2, 4, 5, 7, 9, 11],
    'minor': [0, 2, 3, 5, 7, 8, 10],
    'pentatonic': [0, 3, 5, 7, 10],
    'blues': [0, 3, 5, 6, 7, 10],
  };

  /// Returns the absolute chromatic indices for a scale starting at [rootNoteIndex].
  List<int> getScaleNotes(int rootNoteIndex, String scaleType) {
    final formula = scaleFormulas[scaleType];
    if (formula == null) throw ArgumentError('Unknown scale type: $scaleType');

    return formula.map((interval) => (rootNoteIndex + interval) % 12).toList();
  }

  /// Filters a generated fretboard to return only FretCells that match the scale.
  List<FretCell> getScaleFrets(
    Map<int, List<FretCell>> fretboard,
    int rootNoteIndex,
    String scaleType,
  ) {
    final scaleNotes = getScaleNotes(rootNoteIndex, scaleType);
    final List<FretCell> matched = [];

    // Fretboard keys are 1..6 strings
    for (int stringNum = 1; stringNum <= 6; stringNum++) {
      final stringFrets = fretboard[stringNum];
      if (stringFrets != null) {
        for (final cell in stringFrets) {
          if (scaleNotes.contains(cell.noteIndex)) {
            matched.add(cell);
          }
        }
      }
    }

    return matched;
  }

  /// Returns only the FretCells that match the root note across the fretboard.
  List<FretCell> getRootFrets(Map<int, List<FretCell>> fretboard, int rootNoteIndex) {
    final List<FretCell> roots = [];

    for (int stringNum = 1; stringNum <= 6; stringNum++) {
      final stringFrets = fretboard[stringNum];
      if (stringFrets != null) {
        for (final cell in stringFrets) {
          if (cell.noteIndex == rootNoteIndex) {
            roots.add(cell);
          }
        }
      }
    }

    return roots;
  }
}
