import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'drift_wash_store.dart';

/// Prijava na mobilnom uređaju, sa pokretanjem bez mreže.
///
/// - Bez mreže aplikacija sme da se otvori samo za ranije potvrđen, neistekao nalog čiji je token u sigurnom
///   skladištu. Takva prijava je nepotvrđena: prikaz radi iz lokalne baze, ali se ništa ne šalje dok sledeći
///   uspešan `/auth/me` ([confirm]) ne potvrdi isti nalog.
/// - Odjava ili istek brišu lokalne podatke, prijavu i projekcije. Neposlate operacije ostaju odvojene po vlasniku
///   i čekaju da se isti nalog ponovo prijavi.
final class OfflineAuthRepository implements AuthRepository {
  OfflineAuthRepository({
    required this.remote,
    required this.store,
    this.clock = const SystemClock(),
    this.network,
    this.storage,
  }) {
    _remoteExpirations = remote.sessionExpired.listen((_) => unawaited(_expire()));
  }

  final AuthRepository remote;
  final DriftWashStore store;
  final Clock clock;

  /// Mrežna sesija; njena generacija se menja pri svakoj prijavi, odjavi i isteku.
  final SessionController? network;

  /// Sigurno skladište tokena; bez njega (fake rad) token se smatra prisutnim.
  final SessionStorage? storage;

  final _expired = StreamController<void>.broadcast();
  final _confirmations = StreamController<UserId>.broadcast();
  late final StreamSubscription<void> _remoteExpirations;

  Session? _session;
  bool _confirmed = false;
  int _generation = 0;
  Future<bool>? _confirming;

  /// Trenutna prijava na uređaju, potvrđena ili ne.
  Session? get session => _session;

  bool get isConfirmed => _confirmed;

  /// Emituje vlasnika posle svake potvrde prijave na serveru; tada red sme da krene.
  Stream<UserId> get confirmations => _confirmations.stream;

  @override
  Stream<void> get sessionExpired => _expired.stream;

  /// Potvrđeni korisnik i generacija mrežne prijave, za `WashSync` i osvežavanje.
  ///
  /// `null` dok korisnik nije prijavljen, dok prijava nije potvrđena na serveru ili posle isteka.
  ({UserId owner, int generation})? activeSession() {
    final session = _session;
    if (session == null || !_confirmed || !clock.now().isBefore(session.expiresAt)) return null;
    final network = this.network;
    if (network != null && !network.isActive) return null;
    return (owner: session.user.id, generation: network?.generation ?? _generation);
  }

  @override
  Future<Session?> restore() async {
    final Session? confirmed;
    try {
      confirmed = await remote.restore();
    } on NetworkException {
      final saved = await store.signedInAccount();
      if (saved == null || !clock.now().isBefore(saved.expiresAt) || !await _hasToken()) rethrow;
      _start(saved, confirmed: false);
      return saved;
    }
    if (confirmed == null) {
      await _forgetSignedIn();
      return null;
    }
    await _accept(confirmed);
    return confirmed;
  }

  @override
  Future<Session> login({required String username, required String password}) async {
    final session = await remote.login(username: username, password: password);
    await _accept(session);
    return session;
  }

  @override
  Future<void> logout() async {
    final owner = _session?.user.id;
    try {
      await remote.logout();
    } on NetworkException {
      // Bez mreže uređaj se ipak odjavljuje: token i lokalni podaci se brišu, a red čeka istog vlasnika.
      await storage?.delete();
      network?.clear();
    }
    _clear();
    if (owner != null) await store.forgetOwner(owner);
  }

  /// Ponovni `/auth/me` za prijavu otvorenu bez mreže. Vraća da li je prijava sada potvrđena.
  Future<bool> confirm() async {
    final session = _session;
    if (session == null) return false;
    if (_confirmed) return true;
    return _confirming ??= _confirmOnce(session).whenComplete(() => _confirming = null);
  }

  Future<bool> _confirmOnce(Session offline) async {
    final Session? current;
    try {
      current = await remote.restore();
    } on RepositoryException {
      return false;
    }
    if (_session != offline) return false;
    if (current == null || current.user.id != offline.user.id) {
      await _expire();
      return false;
    }
    await _accept(current);
    return true;
  }

  /// Istek po satu uređaja: prijava se završava i bez odgovora servera.
  Future<void> checkExpiry() async {
    final session = _session;
    if (session != null && !clock.now().isBefore(session.expiresAt)) await _expire();
  }

  Future<void> _accept(Session session) async {
    await store.saveAccount(session);
    _start(session, confirmed: true);
    _confirmations.add(session.user.id);
  }

  void _start(Session session, {required bool confirmed}) {
    _session = session;
    _confirmed = confirmed;
    _generation++;
  }

  void _clear() {
    _session = null;
    _confirmed = false;
    _generation++;
  }

  Future<void> _expire() async {
    final session = _session;
    if (session == null) return;
    _clear();
    await storage?.delete();
    network?.clear();
    await store.forgetOwner(session.user.id);
    _expired.add(null);
  }

  Future<void> _forgetSignedIn() async {
    final saved = await store.signedInAccount();
    _clear();
    if (saved != null) await store.forgetOwner(saved.user.id);
  }

  Future<bool> _hasToken() async => storage == null || await storage!.read() != null;

  Future<void> dispose() async {
    await _remoteExpirations.cancel();
    await _expired.close();
    await _confirmations.close();
  }
}
