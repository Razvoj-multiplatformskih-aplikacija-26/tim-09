import 'dart:async';

import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'drift_wash_store.dart';
import 'offline_auth_repository.dart';

/// Pokreće slanje reda i osvežavanje za prijavljeni deo aplikacije; živi tačno koliko i on.
///
/// Okidači: otvaranje prijavljenog dela ([start]), svakih [interval], povratak u prvi plan i vraćanje veze
/// ([nudge]), posle upisa u red i posle svake potvrde prijave na serveru.
///
/// Svaka provera (okidač ili ručno osvežavanje) ide do servera i objavljuje ishod u [connection]:
/// `null` posle uspeha, a razlog kada server nije dostupan. Tako lista sama pokaže prekid i sama ga skloni.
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
  final _connection = StreamController<Object?>.broadcast();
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

  /// Ishod poslednje provere servera: `null` kada je veza radila, inače razlog prekida.
  Stream<Object?> get connection => _connection.stream;

  /// Proverava prijavu, šalje red i osvežava prikaz sa servera.
  void nudge() {
    if (_closed) return;
    unawaited(_checking ??= _check().whenComplete(() => _checking = null));
  }

  /// Ručno osvežavanje: prvo red, pa sveža lista u lokalnu bazu. Baca izuzetak kada server nije dostupan.
  Future<void> refresh() async {
    if (_closed) return;
    try {
      await _contact();
      _publish(null);
    } on SessionExpiredException {
      rethrow;
    } on RepositoryException catch (cause) {
      _publish(cause);
      rethrow;
    }
  }

  Future<void> _check() async {
    try {
      await auth.checkExpiry();
      if (_closed || auth.session?.user.id != owner) return;
      await _contact();
      _publish(null);
    } on SessionExpiredException {
      // Prijava je istekla; AuthBloc vraća korisnika na prijavu.
    } on RepositoryException catch (cause) {
      // Bez mreže: sledeći okidač pokušava ponovo, a lista prikazuje prekid.
      _publish(cause);
    }
  }

  /// Jedan odlazak do servera: potvrda prijave, slanje reda i sveža lista.
  Future<void> _contact() async {
    if (!await auth.confirm()) {
      if (auth.session == null) throw const SessionExpiredException();
      throw const NetworkException('Prijava nije potvrđena na serveru.');
    }
    await _wash.sync();
    if (_closed) return;
    await store.refresh(owner);
  }

  void _publish(Object? cause) {
    if (!_closed) _connection.add(cause);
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
    await _connection.close();
  }
}
