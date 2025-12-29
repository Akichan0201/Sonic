import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:sonic/core/audio/audio_generator.dart';

/// Custom source to play in-memory WAV data.
class SonicAudioSource extends StreamAudioSource {
  final Uint8List bytes;
  SonicAudioSource(this.bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(bytes.sublist(start, end)),
      contentType: 'audio/wav',
    );
  }
}

/// Service to manage SONIC audio playback.
class SonicAudioService {
  final AudioPlayer _player = AudioPlayer();

  /// Plays a single sine wave tone.
  Future<void> playTone({
    required double frequency,
    required double durationSeconds,
    double volume = 0.5,
  }) async {
    final Uint8List wavBytes = AudioGenerator.generateTone(
      frequency: frequency,
      durationSeconds: durationSeconds,
      volume: volume,
    );
    
    await _player.setAudioSource(SonicAudioSource(wavBytes));
    await _player.play();
  }

  /// Plays two tones sequentially (Reference -> Target).
  Future<void> playSequence({
    required double refFreq,
    required double targetFreq,
    double durationSeconds = 0.8,
    double pauseSeconds = 0.4,
  }) async {
    // Generate both
    final refBytes = AudioGenerator.generateTone(
      frequency: refFreq,
      durationSeconds: durationSeconds,
    );
    final targetBytes = AudioGenerator.generateTone(
      frequency: targetFreq,
      durationSeconds: durationSeconds,
    );

    // Using ConcatenatingAudioSource for gapless transition if needed, 
    // but for simple sequences with pause, we can do manual or use ClippingAudioSource.
    // Here we'll use a simple sequential logic.
    
    await _player.setAudioSource(SonicAudioSource(refBytes));
    await _player.play();
    
    await Future.delayed(Duration(milliseconds: (durationSeconds * 1000 + pauseSeconds * 1000).toInt()));
    
    await _player.setAudioSource(SonicAudioSource(targetBytes));
    await _player.play();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
