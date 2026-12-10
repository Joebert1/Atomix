import 'dart:async';

import 'package:flutter/foundation.dart';

/// A pausable countdown used by every timed session activity.
///
/// Timing is tick-driven rather than wall-clock-driven: the internal
/// [Timer.periodic] simply calls [tick] once a second, and tests drive the
/// same entry point directly. That keeps the logic deterministic without any
/// fake-clock dependency.
class CountdownTimer extends ChangeNotifier {
  final int totalSeconds;

  /// When false the internal periodic timer is never started, which is what
  /// unit tests and previews want.
  final bool autoStart;

  CountdownTimer({required this.totalSeconds, this.autoStart = true})
    : assert(totalSeconds > 0, 'totalSeconds must be positive'),
      _remaining = totalSeconds {
    if (autoStart) start();
  }

  int _remaining;
  Timer? _ticker;

  int get remaining => _remaining;

  bool get isRunning => _ticker != null;

  bool get isExpired => _remaining <= 0;

  /// 1.0 when full, 0.0 when finished.
  double get fraction => totalSeconds == 0 ? 0 : _remaining / totalSeconds;

  String get label {
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void start() {
    if (isRunning || isExpired) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
  }

  void reset() {
    pause();
    _remaining = totalSeconds;
    notifyListeners();
  }

  /// Adds (or, with a negative value, removes) whole seconds.
  void adjust(int delta) {
    final next = (_remaining + delta).clamp(0, totalSeconds);
    if (next == _remaining) return;
    _remaining = next;
    if (_remaining == 0) pause();
    notifyListeners();
  }

  /// Advances the clock by exactly one second.
  @visibleForTesting
  void tick() {
    if (_remaining <= 0) {
      pause();
      return;
    }
    _remaining -= 1;
    if (_remaining == 0) {
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }
}
