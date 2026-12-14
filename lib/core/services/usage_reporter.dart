import 'dart:async';
import 'dart:io';

import '../config/app_version.dart';

/// Tells the Introduce server that a copy of the app is in use.
///
class UsageReporter {
  UsageReporter({
    required Future<void> Function(Map<String, dynamic> body) send,
    required Future<String> Function() installId,
    this.version = appVersion,
    String? platform,
    this.every = const Duration(hours: 24),
  }) : _send = send,
       _installId = installId,
       _platform = platform ?? Platform.operatingSystem;

  final Future<void> Function(Map<String, dynamic> body) _send;
  final Future<String> Function() _installId;
  final String version;
  final String _platform;
  final Duration every;
  Timer? _timer;
  Future<void> _pending = Future.value();
  bool _launched = false;

  void launch() {
    if (_launched) return;
    _launched = true;
    unawaited(_enqueue('app_launch'));
  }

  void signupStarted() => unawaited(_enqueue('signup_started'));
  void signupCompleted() => unawaited(_enqueue('signup_completed'));

  void start() {
    if (_timer != null) return;
    unawaited(reportOpened());
    _timer = Timer.periodic(every, (_) => unawaited(reportOpened()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> reportOpened() => _enqueue('app_open');

  Future<void> _enqueue(String name) => _pending = _pending.then((_) => _report(name));

  Future<void> _report(String name) async {
    try {
      final body = {
        'name': name,
        'platform': _platform,
        'app_version': version,
        'install_id': await _installId(),
      };
      try {
        await _send(body);
      } catch (_) {
        if (name == 'app_open') return;
        await Future<void>.delayed(const Duration(seconds: 3));
        await _send(body);
      }
    } catch (_) {
      // Offline, or the server is down: this copy is counted next time.
    }
  }
}
