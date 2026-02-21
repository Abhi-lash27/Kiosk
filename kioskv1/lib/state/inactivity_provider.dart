import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivepass_kiosk/router/app_router.dart';
import 'package:drivepass_kiosk/state/session_provider.dart';

const _kInactivityDuration = Duration(seconds: 90);

/// Provides an inactivity timer that resets to the welcome screen
/// when the user has been idle for [_kInactivityDuration].
final inactivityProvider = StateNotifierProvider<InactivityNotifier, Duration>((ref) {
  return InactivityNotifier(ref);
});

class InactivityNotifier extends StateNotifier<Duration> {
  final Ref _ref;
  Timer? _timer;
  DateTime _lastActivity = DateTime.now();

  InactivityNotifier(this._ref) : super(_kInactivityDuration) {
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final elapsed = DateTime.now().difference(_lastActivity);
      final remaining = _kInactivityDuration - elapsed;
      if (remaining.isNegative || remaining == Duration.zero) {
        _onInactive();
      } else {
        state = remaining;
      }
    });
  }

  /// Call this on any user interaction
  void registerActivity(GoRouter router) {
    _lastActivity = DateTime.now();
    state = _kInactivityDuration;
  }

  void _onInactive() {
    _ref.read(sessionProvider.notifier).reset();
    // Navigate back to welcome — use navigatorKey approach or GoRouter redirect
    // The KioskScaffold observes this state and redirects accordingly.
    state = Duration.zero;
  }

  double get progressFraction {
    if (_kInactivityDuration.inSeconds == 0) return 0;
    return state.inSeconds / _kInactivityDuration.inSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
