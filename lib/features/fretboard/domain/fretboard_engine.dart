import 'fret_cell.dart';

class FretboardEngine {
  final int maxFrets;

  FretboardEngine({this.maxFrets = 15});

  Map<int, List<FretCell>> generateFretboard() {
    final Map<int, List<FretCell>> board = {};

    for (var stringData in FretboardConstants.standardTuning) {
      final int stringNum = stringData['string'];
      final String openNote = stringData['openNote'];
      final int openOctave = stringData['openOctave'];

      board[stringNum] = _generateString(stringNum, openNote, openOctave);
    }

    return board;
  }

  List<FretCell> _generateString(int stringNum, String openNote, int startOctave) {
    final List<FretCell> frets = [];
    int currentNoteIndex = FretboardConstants.chromaticNotes.indexOf(openNote);
    int currentOctave = startOctave;

    for (int fret = 0; fret <= maxFrets; fret++) {
      final noteName = FretboardConstants.chromaticNotes[currentNoteIndex];
      
      frets.add(FretCell(
        string: stringNum,
        fret: fret,
        note: noteName,
        noteIndex: currentNoteIndex,
        octave: currentOctave,
      ));

      // Prepare for next fret
      currentNoteIndex++;
      if (currentNoteIndex >= 12) {
        currentNoteIndex = 0;
        currentOctave++;
      }
    }

    return frets;
  }

  FretCell getNoteAt(int string, int fret) {
    final board = generateFretboard();
    return board[string]![fret];
  }

  List<FretCell> getAllNotes() {
    final board = generateFretboard();
    return board.values.expand((element) => element).toList();
  }
}
