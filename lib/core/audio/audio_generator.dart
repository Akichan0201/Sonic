import 'dart:math';
import 'dart:typed_data';

enum WaveType { sine, square, sawtooth }

/// Utility to generate audio tones in memory.
class AudioGenerator {
  static const int sampleRate = 44100;
  static const int bitDepth = 16;

  /// Generates a tone and returns it as a Uint8List (WAV format).
  static Uint8List generateTone({
    required double frequency,
    required double durationSeconds,
    double volume = 0.5,
    WaveType type = WaveType.sine,
  }) {
    final int numSamples = (sampleRate * durationSeconds).toInt();
    final ByteData pcmData = ByteData(numSamples * 2);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      double sample = 0;

      switch (type) {
        case WaveType.sine:
          sample = sin(2 * pi * frequency * t);
          break;
        case WaveType.square:
          sample = sin(2 * pi * frequency * t) >= 0 ? 1.0 : -1.0;
          break;
        case WaveType.sawtooth:
          sample = 2 * (t * frequency - (t * frequency + 0.5).floor());
          break;
      }

      final int value = (sample * volume * 32767).toInt();
      pcmData.setInt16(i * 2, value, Endian.little);
    }

    return _createWavHeader(pcmData.buffer.asUint8List());
  }

  /// Wraps PCM data with a standard WAV header.
  static Uint8List _createWavHeader(Uint8List pcmData) {
    final int fileSize = 36 + pcmData.length;
    final ByteData header = ByteData(44);

    // RIFF header
    header.setUint8(0, 0x52); // R
    header.setUint8(1, 0x49); // I
    header.setUint8(2, 0x46); // F
    header.setUint8(3, 0x46); // F
    header.setUint32(4, fileSize, Endian.little);
    header.setUint8(8, 0x57); // W
    header.setUint8(9, 0x41); // A
    header.setUint8(10, 0x56); // V
    header.setUint8(11, 0x45); // E

    // fmt subchunk
    header.setUint8(12, 0x66); // f
    header.setUint8(13, 0x6d); // m
    header.setUint8(14, 0x74); // t
    header.setUint8(15, 0x20); // _
    header.setUint32(16, 16, Endian.little); // Size of fmt chunk
    header.setUint16(20, 1, Endian.little); // PCM format
    header.setUint16(22, 1, Endian.little); // Mono
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    header.setUint16(32, 2, Endian.little); // Block align
    header.setUint16(34, 16, Endian.little); // Bits per sample

    // data subchunk
    header.setUint8(36, 0x64); // d
    header.setUint8(37, 0x61); // a
    header.setUint8(38, 0x74); // t
    header.setUint8(39, 0x61); // a
    header.setUint32(40, pcmData.length, Endian.little);

    final Uint8List wavFile = Uint8List(44 + pcmData.length);
    wavFile.setAll(0, header.buffer.asUint8List());
    wavFile.setAll(44, pcmData);

    return wavFile;
  }
}
