import 'dart:async';

import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'drift_wash_store.dart';
import 'offline_auth_repository.dart';

/// Pokreće slanje reda i osvežavanje za prijavljeni deo aplikacije; živi tačno koliko i on.
///
/// Okidači: otvaranje prijavljenog dela ([start]), svakih [interval], povratak u prvi plan i vraćanje veze
/// ([nudge]), posle upisa u red i posle svake potvrde prijave na serveru.
final class FieldSync {
  FieldSync({
    required this.owner,
    required this.store,
    required this.auth,
    required WashChangeSender sender,
    this.clock = const SystemClock(),
    this.interval = const Duration(seconds: 5),
    this.connectivity,
  }) : _wash = WashSync(
         queue: store,
         sender: sender,
         activeSession: auth.activeSession,
         clock: clock,
         interval: interval,
       );

  final UserId owner;
  final DriftWashStore store;
  final OfflineAuthRepository auth;
  final Clock clock;
  final Duration interval;

  /// Događaj pri svakom vraćanju mrežne veze.
  final Stream<void>? connectivity;

  final WashSync _wash;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _timer;
  Future<void>? _checking;
  bool _closed = false;

  void start() {
    if (_closed || _timer != null) return;
    _wash.start();
    _timer = Timer.periodic(interval, (_) => nudge());
    _subscriptions
      ..add(auth.confirmations.where((id) => id == owner).listen((_) => unawaited(_afterConfirmation())))
      ..add(connectivity?.listen((_) => nudge()) ?? const Stream<void>.empty().listen(null));
  }

  /// Proverava prijavu, šalje red i, posle odbijanja, osvežava prikaz sa servera.
  void nudge() {
    if (_closed) return;
    unawaited(_checking ??= _check().whenComplete(() => _checking = null));
  }

  /// Ručno osvežavanje: prvo red, pa sveža lista u lokalnu bazu. Baca izuzetak kada server nije dostupan.
  Future<void> refresh() async {
    if (_closed) return;
    await auth.confirm();
    await _wash.sync();
    if (_closed) return;
    await store.refresh(owner);
  }

  Future<void> _check() async {
    try {
      await auth.checkExpiry();
      if (_closed || auth.session?.user.id != owner) return;
      if (!await auth.confirm()) return;
      await _wash.sync();
      if (!_closed && await store.needsRefresh(owner)) await store.refresh(owner);
    } on RepositoryException {
      // Bez mreže: sledeći okidač pokušava ponovo.
    }
  }

  Future<void> _afterConfirmation() async {
    if (_closed) return;
    try {
      await _wash.sync();
    } on RepositoryException {
      // Sledeći okidač pokušava ponovo.
    }
  }

  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    // Tajmer reda se gasi odmah, pre prvog čekanja.
    final closing = _wash.close();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await closing;
    await _checking;
  }
}
