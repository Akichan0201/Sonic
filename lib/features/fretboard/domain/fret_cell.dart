class FretCell {
  final int string; // 1-6
  final int fret;   // 0-15
  final String note;
  final int noteIndex; // 0-11
  final int octave;

  FretCell({
    required this.string,
    required this.fret,
    required this.note,
    required this.noteIndex,
    required this.octave,
  });

  @override
  String toString() => 'String $string, Fret $fret: $note ($octave)';
}

class FretboardConstants {
  static const List<String> chromaticNotes = [
    "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"
  ];

  static const List<Map<String, dynamic>> standardTuning = [
    {"string": 6, "openNote": "E", "openOctave": 2},
    {"string": 5, "openNote": "A", "openOctave": 2},
    {"string": 4, "openNote": "D", "openOctave": 3},
    {"string": 3, "openNote": "G", "openOctave": 3},
    {"string": 2, "openNote": "B", "openOctave": 3},
    {"string": 1, "openNote": "E", "openOctave": 4},
  ];
}
