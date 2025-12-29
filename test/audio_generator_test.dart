import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonic/core/audio/audio_generator.dart';

void main() {
  group('AudioGenerator Tests', () {
    test('generateSineWave returns a non-empty Uint8List', () {
      final bytes = AudioGenerator.generateSineWave(
        frequency: 440,
        durationSeconds: 0.1,
      );
      expect(bytes, isNotEmpty);
    });

    test('WAV header contains "RIFF" and "WAVE"', () {
      final bytes = AudioGenerator.generateSineWave(
        frequency: 440,
        durationSeconds: 0.1,
      );
      
      // RIFF
      expect(bytes[0], 0x52); // R
      expect(bytes[1], 0x49); // I
      expect(bytes[2], 0x46); // F
      expect(bytes[3], 0x46); // F
      
      // WAVE
      expect(bytes[8], 0x57); // W
      expect(bytes[9], 0x41); // A
      expect(bytes[10], 0x56); // V
      expect(bytes[11], 0x45); // E
    });

    test('WAV file size matches header declaration', () {
      final bytes = AudioGenerator.generateSineWave(
        frequency: 440,
        durationSeconds: 0.5,
      );
      
      final byteData = bytes.buffer.asByteData();
      final declaredSize = byteData.getUint32(4, Endian.little);
      
      expect(declaredSize, bytes.length - 8);
    });
  });
}
