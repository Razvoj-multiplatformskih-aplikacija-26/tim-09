import 'dart:async';

import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/wash_change_queue.dart';
import 'repository_exception.dart';

final class WashSync {
  WashSync({
    required this.queue,
    required this.sender,
    required this.activeSession,
    this.clock = const SystemClock(),
    this.interval = const Duration(seconds: 5),
  });

  final WashChangeQueue queue;
  final WashChangeSender sender;
  final ({UserId owner, int generation})? Function() activeSession;
  final Clock clock;
  final Duration interval;

  Timer? _timer;
  Future<void>? _running;
  bool _closed = false;

  void start() {
    if (_closed || _timer != null) return;
    _timer = Timer.periodic(interval, (_) => _tick());
    _tick();
  }

  void _tick() =>
      unawaited(sync().catchError((Object error) => Zone.current.handleUncaughtError(error, StackTrace.current)));

  Future<void> sync() {
    if (_closed) return Future.value();
    return _running ??= _sendQueue().whenComplete(() => _running = null);
  }

  Future<void> _sendQueue() async {
    final session = activeSession();
    if (session == null) return;
    bool current() => !_closed && activeSession() == session;
    while (current()) {
      final item = await queue.first(session.owner);
      if (!current() || item == null || item.nextAttemptAt.isAfter(clock.now())) return;
      final operation = item.change;
      if (operation.ownerId != session.owner) throw StateError('Queue returned an operation for a different user.');
      final Result<WashRequest?> result;
      try {
        result = await sender.send(operation);
      } on SessionExpiredException {
        return;
      } on RepositoryException catch (error) {
        if (!current()) return;
        if (error case ProtocolException(:final statusCode?)
            when statusCode >= 400 && statusCode < 500 && statusCode != 408 && statusCode != 429) {
          await queue.reject(operation, RemoteRuleViolation('sync_refused', const {}));
          continue;
        }
        final attempts = item.attempts + 1;
        final delay = Duration(seconds: 5 << item.attempts.clamp(0, 4));
        await queue.retry(operation, attempts: attempts, nextAttemptAt: clock.now().add(delay));
        return;
      }
      if (!current()) return;
      switch (result) {
        case Success(:final value):
          await queue.confirm(operation, value);
        case Failure(:final error):
          await queue.reject(operation, error);
      }
    }
  }

  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    await _running;
  }
}
