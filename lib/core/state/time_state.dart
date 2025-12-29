import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimeState {
  final double currentTime;
  final bool isRunning;

  TimeState({this.currentTime = 0.0, this.isRunning = false});

  TimeState copyWith({double? currentTime, bool? isRunning}) {
    return TimeState(
      currentTime: currentTime ?? this.currentTime,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class TimeNotifier extends StateNotifier<TimeState> {
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  TimeNotifier() : super(TimeState());

  void start() {
    if (state.isRunning) return;
    _stopwatch.start();
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      state = state.copyWith(currentTime: _stopwatch.elapsedMilliseconds / 1000.0);
    });
  }

  void stop() {
    _stopwatch.stop();
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    stop();
    _stopwatch.reset();
    state = TimeState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final timeProvider = StateNotifierProvider<TimeNotifier, TimeState>((ref) {
  return TimeNotifier();
});
