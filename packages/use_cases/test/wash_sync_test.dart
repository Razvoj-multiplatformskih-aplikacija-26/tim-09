import 'dart:async';

import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

const owner = UserId('washer-a');
const other = UserId('washer-b');

WashChange change(String key, {UserId user = owner}) => WashChange(
  key: key,
  ownerId: user,
  requestId: const WashRequestId('request'),
  kind: WashChangeKind.start,
  expectedVersion: 0,
);

final class TestClock implements Clock {
  DateTime value = DateTime.utc(2026, 12, 13);
  @override
  DateTime now() => value;
}

final class TestQueue implements WashChangeQueue {
  TestQueue(List<WashChange> changes, DateTime now)
    : rows = [for (final change in changes) (change: change, attempts: 0, nextAttemptAt: now)];

  final List<QueuedWashChange> rows;
  final rejected = <String, DomainError>{};
  final confirmed = <String>[];

  @override
  Future<QueuedWashChange?> first(UserId owner) async => rows.where((row) => row.change.ownerId == owner).firstOrNull;

  @override
  Future<void> confirm(WashChange change, WashRequest? current) async {
    rows.removeWhere((row) => row.change.key == change.key);
    confirmed.add(change.key);
  }

  @override
  Future<void> reject(WashChange change, DomainError reason) async {
    rows.removeWhere((row) => row.change.key == change.key);
    rejected[change.key] = reason;
  }

  @override
  Future<void> retry(WashChange change, {required int attempts, required DateTime nextAttemptAt}) async {
    final index = rows.indexWhere((row) => row.change.key == change.key);
    rows[index] = (change: change, attempts: attempts, nextAttemptAt: nextAttemptAt);
  }
}

final class Sender implements WashChangeSender {
  Sender(this.action);
  final Future<Result<WashRequest?>> Function(WashChange) action;
  final sent = <String>[];

  @override
  Future<Result<WashRequest?>> send(WashChange change) {
    sent.add(change.key);
    return action(change);
  }
}

void main() {
  test('timeout ostavlja isti ključ i rok čekanja i posle ponovnog pokretanja motora', () async {
    final clock = TestClock();
    final queue = TestQueue([change('one'), change('two')], clock.now());
    final first = Sender((_) async => throw const NetworkException('timeout', timedOut: true));
    final running = WashSync(
      queue: queue,
      sender: first,
      clock: clock,
      activeSession: () => (owner: owner, generation: 1),
    );
    await running.sync();
    await running.close();
    expect(queue.rows.first.attempts, 1);
    expect(queue.rows.first.nextAttemptAt, clock.now().add(const Duration(seconds: 5)));

    final second = Sender((_) async => const Success(null));
    final restarted = WashSync(
      queue: queue,
      sender: second,
      clock: clock,
      activeSession: () => (owner: owner, generation: 2),
    );
    await restarted.sync();
    expect(second.sent, isEmpty);
    clock.value = clock.value.add(const Duration(seconds: 5));
    await restarted.sync();
    expect(second.sent, ['one', 'two']);
    expect(queue.rows, isEmpty);
    expect(first.sent, ['one']);
  });

  test('istek i promena naloga čuvaju red, a drugi korisnik šalje samo svoje operacije', () async {
    final clock = TestClock();
    final queue = TestQueue([change('one'), change('two', user: other)], clock.now());
    var session = (owner: owner, generation: 1);
    final sender = Sender((op) async {
      if (op.ownerId == owner) throw const SessionExpiredException();
      return const Success(null);
    });
    final sync = WashSync(queue: queue, sender: sender, clock: clock, activeSession: () => session);
    await sync.sync();
    expect(queue.rows, hasLength(2));
    expect(queue.rows.first.attempts, 0);
    session = (owner: other, generation: 2);
    await sync.sync();
    expect(queue.confirmed, ['two']);
    expect(queue.rows.single.change.key, 'one');
  });

  test('odbijanje izlazi iz reda, ali naredna operacija i dalje ide serveru', () async {
    final clock = TestClock();
    final queue = TestQueue([change('one'), change('two')], clock.now());
    final sender = Sender((op) async => op.key == 'one' ? const Failure(RequestChanged()) : const Success(null));
    final sync = WashSync(
      queue: queue,
      sender: sender,
      clock: clock,
      activeSession: () => (owner: owner, generation: 1),
    );
    await sync.sync();
    expect(queue.rejected['one'], isA<RequestChanged>());
    expect(queue.confirmed, ['two']);
    expect(queue.rows, isEmpty);
  });

  test('dva okidača dele jedno slanje, a odgovor stare sesije se ignoriše', () async {
    final clock = TestClock();
    final queue = TestQueue([change('one')], clock.now());
    final response = Completer<Result<WashRequest?>>();
    final started = Completer<void>();
    final sender = Sender((_) {
      started.complete();
      return response.future;
    });
    var generation = 1;
    final sync = WashSync(
      queue: queue,
      sender: sender,
      clock: clock,
      activeSession: () => (owner: owner, generation: generation),
    );
    final first = sync.sync();
    await started.future;
    final second = sync.sync();
    generation++;
    response.complete(const Success(null));
    await Future.wait([first, second]);
    expect(sender.sent, ['one']);
    expect(queue.confirmed, isEmpty);
    expect(queue.rows, hasLength(1));
  });
}
