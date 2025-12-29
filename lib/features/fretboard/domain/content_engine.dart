import 'package:sonic/features/fretboard/domain/fret_cell.dart';

class ContentEngine {
  /// Provides the "Understand" content for a specific key and scale.
  Map<String, String> getUnderstandContent(int keyIndex, String scaleType) {
    final noteName = FretboardConstants.chromaticNotes[keyIndex];
    
    switch (scaleType) {
      case 'major':
        return {
          'feel': 'Terang, Bahagia, dan Stabil.',
          'explanation': 'Skala $noteName Major adalah fondasi dari sebagian besar musik modern. Terdiri dari 7 nada yang membentuk harmoni yang sangat seimbang.',
          'usage': 'Gunakan ini untuk lagu-lagu pop, anthem, dan melodi yang ingin terdengar optimis.',
        };
      case 'minor':
        return {
          'feel': 'Sedih, Melankolis, atau Serius.',
          'explanation': 'Skala $noteName Minor memberikan nuansa emosional yang lebih dalam. Jarak nada ke-3 yang lebih rendah menciptakan ketegangan yang khas.',
          'usage': 'Sangat cocok untuk genre ballad, rock emosional, dan melodi yang bercerita tentang kesedihan.',
        };
      case 'pentatonic':
        return {
          'feel': 'Aman, Bluesy, dan Mengalir.',
          'explanation': 'Hanya menggunakan 5 nada paling krusial. Skala ini menghapus nada yang berpotensi "bentrok", sehingga hampir semua nada terdengar bagus.',
          'usage': 'Ini adalah "senjata rahasia" gitaris untuk improvisasi solo blues dan rock.',
        };
      case 'blues':
        return {
          'feel': 'Gritty, "Nakal", dan Jiwa Blues.',
          'explanation': 'Variasi dari pentatonic dengan tambahan "Blue Note" (nada ke-6 di rumus). Nada inilah yang memberikan rasa "gesekan" yang memuaskan.',
          'usage': 'Gunakan untuk memberikan karakter pada permainan gitar Anda agar lebih ekspresif.',
        };
      default:
        return {
          'feel': 'Unik dan Eksperimental.',
          'explanation': 'Pola nada ini memberikan tantangan baru bagi telinga Anda.',
          'usage': 'Teruslah bereksplorasi untuk menemukan di mana nada-nada ini terdengar pas.',
        };
    }
  }
}
