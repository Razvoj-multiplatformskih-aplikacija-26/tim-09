import 'package:api_client/api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:platform_adapters/platform_adapters.dart';
import 'package:use_cases/testing.dart';
import 'package:use_cases/use_cases.dart';

import 'data/channel_wash_location.dart';
import 'data/fake_car_wash.dart';
import 'data/offline/drift_wash_store.dart';
import 'data/offline/field_sync.dart';
import 'data/offline/local_database.dart';
import 'data/offline/offline_auth_repository.dart';

/// Jedino mesto gde se biraju implementacije. Ekrani i Bloc-ovi ne znaju da li rade sa serverom ili fake podacima.
///
/// Lista i detalj se čitaju iz lokalne baze ([store]); server je izvor istine za preuzimanje i red radnji.
final class AppDependencies {
  AppDependencies._({
    required this.clock,
    required this.database,
    required this.store,
    required this.auth,
    required this.changeSender,
    required WashRequestRepository requests,
    this.location,
    this.connectivity,
    this.fakeCarWash,
    this.fakeAuth,
    this.networkSession,
  }) : submitRequest = SubmitRequest(requests: requests);

  factory AppDependencies.network({required Uri baseUrl, Clock clock = const SystemClock(), QueryExecutor? database}) {
    final api = CarWashApi(
      baseUrl: baseUrl,
      client: createHttpClient(),
      session: SessionController(transport: platformTransport),
    );
    final requests = HttpWashRequestRepository(api);
    final storage = platformTransport == SessionTransport.bearer ? SecureSessionStorage() : null;
    final db = LocalDatabase(database ?? driftDatabase(name: 'carwash'));
    late final OfflineAuthRepository auth;
    final store = DriftWashStore(db: db, remote: requests, activeSession: () => auth.activeSession(), clock: clock);
    auth = OfflineAuthRepository(
      remote: HttpAuthRepository(api: api, application: ClientApplication.mobile, storage: storage),
      store: store,
      clock: clock,
      network: api.session,
      storage: storage,
    );
    return AppDependencies._(
      clock: clock,
      database: db,
      store: store,
      auth: auth,
      changeSender: HttpWashChangeSender(api: api, requests: requests),
      requests: requests,
      location: const ChannelWashLocationReader(),
      connectivity: Connectivity().onConnectivityChanged
          .where((results) => results.any((result) => result != ConnectivityResult.none))
          .map((_) {}),
      networkSession: api.session,
    );
  }

  /// Podaci u memoriji, sa kašnjenjem kao preko mreže; lokalna baza je takođe u memoriji, osim ako se ne preda.
  factory AppDependencies.fake({
    Clock clock = const SystemClock(),
    Duration latency = const Duration(milliseconds: 700),
    User? signedIn = currentClient,
    QueryExecutor? database,
    WashLocationReader? location,
  }) {
    final remoteAuth = InMemoryAuth(
      application: ClientApplication.mobile,
      users: demoUsers,
      clock: clock,
      signedIn: signedIn,
    );
    final carWash = createFakeCarWash(clock: clock, currentUser: () => remoteAuth.currentUser, latency: latency);
    final db = LocalDatabase(database ?? NativeDatabase.memory());
    late final OfflineAuthRepository auth;
    final store = DriftWashStore(db: db, remote: carWash, activeSession: () => auth.activeSession(), clock: clock);
    auth = OfflineAuthRepository(remote: remoteAuth, store: store, clock: clock);
    return AppDependencies._(
      clock: clock,
      database: db,
      store: store,
      auth: auth,
      changeSender: carWash,
      requests: carWash,
      location: location,
      fakeCarWash: carWash,
      fakeAuth: remoteAuth,
    );
  }

  /// Fiksni korisnici postoje samo za fake konfiguraciju i testove; mrežni rad koristi prijavu.
  static const currentClient = User(id: UserId('u-client'), username: 'marko', role: Role.client);

  static const demoUsers = [
    currentClient,
    User(id: UserId('u-other'), username: 'ana', role: Role.client),
    User(id: UserId('u-dispatcher'), username: 'dispecer', role: Role.dispatcher),
    User(id: UserId('u-washer-1'), username: 'nikola', role: Role.washer, washerId: WasherId('w-1')),
  ];

  final Clock clock;
  final LocalDatabase database;
  final DriftWashStore store;
  final OfflineAuthRepository auth;
  final WashChangeSender changeSender;

  /// Kreiranje zahteva ostaje mrežna radnja.
  final SubmitRequest submitRequest;
  final WashLocationReader? location;
  final Stream<void>? connectivity;
  final InMemoryWashRequests? fakeCarWash;
  final InMemoryAuth? fakeAuth;
  final SessionController? networkSession;

  /// Sinhronizacija za prijavljeni deo; zatvara se zajedno sa njim.
  FieldSync syncFor(User user) => FieldSync(
    owner: user.id,
    store: store,
    auth: auth,
    sender: changeSender,
    clock: clock,
    connectivity: connectivity,
  );

  RecordWashChange recordFor(FieldSync sync) =>
      RecordWashChange(requests: store, location: location, afterQueued: sync.nudge);

  Future<void> close() async {
    await auth.dispose();
    await database.close();
  }
}
