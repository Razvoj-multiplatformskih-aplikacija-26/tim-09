import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import '../dependencies.dart';

/// Glavni ekran: crta stanja iz [FieldRequestsBloc] i samo šalje događaje.
///
/// Lista dolazi iz lokalne baze, pa ostaje vidljiva i bez mreže; radnje se beleže u red i prikazuju privremeno
/// dok ih server ne potvrdi ili odbije.
class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FieldRequestsBloc>();
    final user = context.read<User>();
    final washer = user.role == Role.washer;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<FieldRequestsBloc, FieldRequestsState>(
          builder: (context, state) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: RefreshIndicator(
                onRefresh: () async => bloc.add(const FieldRequestsRefreshRequested()),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(CarWashTheme.gutter, 8, CarWashTheme.gutter, 32),
                  children: [
                    const _Greeting(),
                    const SizedBox(height: 20),
                    if (mayCreateRequest(user)) const _OrderHero(),
                    ...switch (state) {
                      FieldRequestsLoading() => const [SizedBox(height: 28), ListSkeleton(cards: 3)],
                      FieldRequestsFailure(:final cause) => [
                        FailureView(
                          message: failureMessage(cause),
                          onRetry: () => bloc.add(const FieldRequestsRefreshRequested()),
                        ),
                      ],
                      FieldRequestsReady(neverLoaded: true, refreshing: true) => const [
                        SizedBox(height: 28),
                        ListSkeleton(cards: 3),
                      ],
                      FieldRequestsReady(neverLoaded: true, :final offline?) => [
                        FailureView(
                          message: failureMessage(offline),
                          onRetry: () => bloc.add(const FieldRequestsRefreshRequested()),
                        ),
                      ],
                      FieldRequestsReady() => [
                        ..._statusLines(context, state),
                        if (state.page.isEmpty)
                          washer
                              ? const EmptyView(
                                  title: 'Nemate dodeljenih aktivnih poslova.',
                                  subtitle: 'Dispečer vam dodeljuje poslove; povucite nadole da osvežite.',
                                )
                              : const EmptyView(
                                  title: 'Još nemate zahteva za pranje.',
                                  subtitle: 'Naručite prvo pranje i perač dolazi do vašeg vozila.',
                                )
                        else
                          ..._requestList(context, state),
                      ],
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _statusLines(BuildContext context, FieldRequestsReady state) {
    final bloc = context.read<FieldRequestsBloc>();
    final refreshedAt = state.refreshedAt;
    return [
      for (final rejection in state.rejected)
        Padding(
          key: ValueKey('rejected-${rejection.key}'),
          padding: const EdgeInsets.only(top: 16),
          child: RejectionBanner(
            rejection: rejection,
            onAcknowledge: () => bloc.add(FieldRejectionAcknowledged(rejection.key)),
          ),
        ),
      if (state.offline != null || refreshedAt != null)
        Padding(
          padding: EdgeInsets.only(top: state.offline != null ? 16 : 12),
          child: ConnectionStatus(state),
        ),
      if (state.pending.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _Strip(icon: Icons.cloud_upload_outlined, text: waitingMessage(state.pending.length)),
        ),
    ];
  }

  List<Widget> _requestList(BuildContext context, FieldRequestsReady state) {
    final bloc = context.read<FieldRequestsBloc>();
    VoidCallback? actionFor(WashRequest request, WashChangeKind kind) {
      if (!state.allows(request, kind) || state.busyId != null) return null;
      if (kind == WashChangeKind.cancel) return () => confirmCancellation(context, request);
      return () => bloc.add(FieldChangeRequested(request, kind));
    }

    void open(WashRequest request) => context.push('/requests/${request.id.value}');
    return [
      if (state.active.isNotEmpty) ...[
        const SectionHeader('Aktivni'),
        for (final request in state.active)
          Padding(
            key: ValueKey(request.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: _ActiveCard(
              request: request,
              washerLate: state.isWasherLate(request),
              pending: state.isPending(request),
              busy: state.isBusy(request),
              onOpen: () => open(request),
              onStart: actionFor(request, WashChangeKind.start),
              onComplete: actionFor(request, WashChangeKind.complete),
              onCancel: actionFor(request, WashChangeKind.cancel),
            ),
          ),
      ],
      if (state.past.isNotEmpty) ...[
        const SectionHeader('Prethodni'),
        Card(
          child: Column(
            children: [
              for (final (index, request) in state.past.indexed) ...[
                if (index > 0) const Divider(indent: 76),
                _PastRow(
                  key: ValueKey(request.id),
                  request: request,
                  pending: state.isPending(request),
                  busy: state.isBusy(request),
                  onOpen: () => open(request),
                  onCancel: actionFor(request, WashChangeKind.cancel),
                ),
              ],
            ],
          ),
        ),
      ],
      PageBar(
        first: state.page.firstNumber,
        last: state.page.lastNumber,
        total: state.page.total,
        onPrevious: state.page.hasPrevious && state.busyId == null
            ? () => bloc.add(FieldRequestsPageRequested(state.page.previousOffset))
            : null,
        onNext: state.page.hasNext && state.busyId == null
            ? () => bloc.add(FieldRequestsPageRequested(state.page.nextOffset))
            : null,
      ),
    ];
  }
}

String waitingMessage(int count) => switch (count) {
  1 => 'Izmena jednog zahteva čeka slanje na server.',
  _ => 'Izmene $count zahteva čekaju slanje na server.',
};

String changeLabel(WashChangeKind kind) => switch (kind) {
  WashChangeKind.start => 'Početak pranja',
  WashChangeKind.complete => 'Završetak pranja',
  WashChangeKind.cancel => 'Otkazivanje',
};

/// Poruka posle radnje; radnja je tada samo zabeležena, a server je potvrđuje kada stigne.
String fieldNoticeMessage(FieldNotice notice) => switch (notice) {
  FieldChangeQueued(kind: WashChangeKind.start, locationFailure: WashLocationFailure.permissionDenied) =>
    'Početak pranja je zabeležen bez lokacije. Dozvola za lokaciju nije data.',
  FieldChangeQueued(kind: WashChangeKind.start, locationFailure: WashLocationFailure.unsupported) =>
    'Početak pranja je zabeležen bez lokacije. Ovaj uređaj ne podržava očitavanje lokacije.',
  FieldChangeQueued(kind: WashChangeKind.start, locationFailure: WashLocationFailure.unavailable) =>
    'Početak pranja je zabeležen bez lokacije. Lokacija trenutno nije dostupna.',
  FieldChangeQueued(kind: WashChangeKind.start) => 'Početak pranja je zabeležen.',
  FieldChangeQueued(kind: WashChangeKind.complete) => 'Završetak pranja je zabeležen.',
  FieldChangeQueued(kind: WashChangeKind.cancel) => 'Otkazivanje je zabeleženo.',
  FieldChangeRefused(:final error) => error.message,
  FieldChangeFailed() => 'Radnja nije zabeležena. Pokušajte ponovo.',
};

/// Odbijena radnja ostaje vidljiva, i posle ponovnog pokretanja, dok je korisnik ne potvrdi.
class RejectionBanner extends StatelessWidget {
  const RejectionBanner({super.key, required this.rejection, required this.onAcknowledge});

  final FieldRejection rejection;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(CarWashTheme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.sync_problem, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${changeLabel(rejection.change.kind)} nije prihvaćen na serveru. ${rejection.reason.message}',
                  style: text?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onAcknowledge,
              style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
              child: const Text('U redu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(CarWashTheme.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ?action,
        ],
      ),
    );
  }
}

/// Stanje veze i vreme poslednjeg uspešnog osvežavanja, isto na listi i na detalju.
/// Bez veze: poruka sa vremenom prikaza i „Pokušaj ponovo“; sa vezom: vreme poslednjeg osvežavanja.
class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus(this.state, {super.key});

  final FieldRequestsReady state;

  @override
  Widget build(BuildContext context) {
    final refreshedAt = state.refreshedAt;
    if (state.offline != null) {
      return _Strip(
        icon: Icons.cloud_off_outlined,
        text: refreshedAt == null
            ? 'Bez veze sa serverom.'
            : 'Bez veze sa serverom. Prikaz od ${formatDateAndTime(refreshedAt.toLocal())}.',
        action: TextButton(
          onPressed: state.refreshing
              ? null
              : () => context.read<FieldRequestsBloc>().add(const FieldRequestsRefreshRequested()),
          child: const Text('Pokušaj ponovo'),
        ),
      );
    }
    return refreshedAt == null ? const SizedBox.shrink() : _RefreshedLine(refreshedAt);
  }
}

/// Kada je lista poslednji put uspešno preuzeta sa servera; vidljivo i dok veza radi.
class _RefreshedLine extends StatelessWidget {
  const _RefreshedLine(this.refreshedAt);

  final DateTime refreshedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.cloud_done_outlined, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(refreshedMessage(refreshedAt), style: theme.textTheme.bodySmall?.copyWith(color: color)),
        ),
      ],
    );
  }
}

String refreshedMessage(DateTime refreshedAt) => 'Povezano · osveženo ${formatDateAndTime(refreshedAt.toLocal())}';

/// Oznaka da prikazano stanje još čeka potvrdu servera.
class PendingBadge extends StatelessWidget {
  const PendingBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_send_outlined, size: 14, color: scheme.onTertiaryContainer),
          const SizedBox(width: 4),
          Text('Čeka slanje', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onTertiaryContainer)),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.read<User>();
    final name = capitalize(user.username);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zdravo, $name · ${user.role.label}',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Semantics(
                header: true,
                child: Text(
                  user.role == Role.washer ? 'Vaši poslovi' : 'Vaša pranja',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ],
          ),
        ),
        const _DebugMenu(),
        PopupMenuButton<void>(
          tooltip: 'Nalog',
          itemBuilder: (context) => [
            PopupMenuItem(
              onTap: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
              child: const ListTile(leading: Icon(Icons.logout), title: Text('Odjavi se')),
            ),
          ],
          child: CircleAvatar(
            radius: 22,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
            child: Text(
              name.isEmpty ? '?' : name[0],
              style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderHero extends StatelessWidget {
  const _OrderHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: CarWashTheme.heroGradient,
        borderRadius: BorderRadius.circular(CarWashTheme.radiusXl),
        boxShadow: [
          BoxShadow(
            color: CarWashTheme.brandColor.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -20,
            child: Icon(Icons.local_car_wash, size: 150, color: Colors.white.withValues(alpha: 0.12)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pranje na vašoj adresi', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  'Perač dolazi do vozila — vi ne morate nigde.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.push('/new'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: CarWashTheme.brandColor,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Novi zahtev'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({
    required this.request,
    required this.onOpen,
    this.onStart,
    this.onComplete,
    this.onCancel,
    this.washerLate = false,
    this.pending = false,
    this.busy = false,
  });

  final WashRequest request;
  final VoidCallback onOpen;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool washerLate;
  final bool pending;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final washAction = onStart != null
        ? FilledButton.icon(onPressed: onStart, icon: const Icon(Icons.play_arrow), label: const Text('Započni pranje'))
        : onComplete != null
        ? FilledButton.icon(onPressed: onComplete, icon: const Icon(Icons.check), label: const Text('Završi pranje'))
        : null;
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconBubble(request.vehicle.type.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatTime(request.slot.start), style: theme.textTheme.headlineSmall),
                              Text(formatDate(request.slot.start), style: muted),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            WashStatusBadge(status: request.status),
                            if (pending) ...[const SizedBox(height: 6), const PendingBadge()],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    WashProgress(status: request.status),
                    const SizedBox(height: 16),
                    _IconLine(
                      Icons.directions_car_outlined,
                      '${request.vehicle.type.label} · ${request.vehicle.plate.value} · ${request.tier.label}',
                    ),
                    const SizedBox(height: 6),
                    _IconLine(Icons.place_outlined, request.address.text),
                    if (washerLate) ...[const SizedBox(height: 12), const _LateBanner()],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              Row(
                children: [
                  Expanded(child: Text(formatPrice(request.price.priceRsd), style: theme.textTheme.titleMedium)),
                  const SizedBox(width: 8),
                  if (busy)
                    const _Busy()
                  else if (washAction != null)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: washAction)
                  else
                    _CancelAction(onCancel: onCancel),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PastRow extends StatelessWidget {
  const _PastRow({
    super.key,
    required this.request,
    required this.onOpen,
    this.onCancel,
    this.pending = false,
    this.busy = false,
  });

  final WashRequest request;
  final VoidCallback onOpen;
  final VoidCallback? onCancel;
  final bool pending;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final accent = request.status.colors(theme.brightness).accent;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            IconBubble(request.vehicle.type.icon, color: accent),
            const SizedBox(width: 16),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${request.vehicle.type.label} · ${request.tier.label}', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(formatDateAndTime(request.slot.start), style: muted),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        WashStatusBadge(status: request.status),
                        if (pending) const PendingBadge(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatPrice(request.price.priceRsd), style: theme.textTheme.titleSmall),
                if (busy) const _Busy() else if (onCancel != null) _CancelAction(onCancel: onCancel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: color)),
        ),
      ],
    );
  }
}

class _LateBanner extends StatelessWidget {
  const _LateBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(CarWashTheme.radiusSm),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 18, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Perač kasni — možete otkazati bez penala.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(14),
    child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
  );
}

class _CancelAction extends StatelessWidget {
  const _CancelAction({required this.onCancel});

  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final cancel = onCancel;
    if (cancel == null) return const SizedBox(height: 48);
    return TextButton(
      onPressed: cancel,
      style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
      child: const Text('Otkaži'),
    );
  }
}

/// Otkazivanje je nepovratno, pa prvo pita. Posle „Da“ ekran samo šalje događaj Bloc-u.
Future<void> confirmCancellation(BuildContext context, WashRequest request) async {
  final bloc = context.read<FieldRequestsBloc>();
  if (await askCancellation(context, request)) {
    bloc.add(FieldChangeRequested(request, WashChangeKind.cancel, reason: 'Otkazao klijent.'));
  }
}

Future<bool> askCancellation(BuildContext context, WashRequest request) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: const Text('Otkazati zahtev?'),
      content: Text('${formatDateAndTime(request.slot.start)}\n${request.address.text}\n\nOvo ne može da se poništi.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Odustani')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          child: const Text('Otkaži zahtev'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Dugmad za demo stanja greške, praznog prikaza i rada bez mreže; postoje samo u debug izdanju i samo uz fake
/// podatke.
class _DebugMenu extends StatelessWidget {
  const _DebugMenu();

  static const _offline = 1 << 30;

  @override
  Widget build(BuildContext context) {
    final dependencies = context.read<AppDependencies>();
    final fake = dependencies.fakeCarWash;
    final auth = dependencies.fakeAuth;
    if (!kDebugMode || fake == null || auth == null) return const SizedBox.shrink();
    void reload() => context.read<FieldRequestsBloc>().add(const FieldRequestsRefreshRequested());
    final offline = fake.failingRequests >= _offline;
    return PopupMenuButton<void>(
      tooltip: 'Simulacija',
      icon: const Icon(Icons.science_outlined),
      itemBuilder: (context) => [
        PopupMenuItem(
          child: const Text('Simuliraj grešku'),
          onTap: () {
            fake.failingRequests = 1;
            reload();
          },
        ),
        PopupMenuItem(
          child: const Text('Simuliraj prazan odgovor'),
          onTap: () {
            fake.emptyResponses = 1;
            reload();
          },
        ),
        PopupMenuItem(
          child: Text(offline ? 'Vrati vezu' : 'Prekini vezu'),
          onTap: () {
            fake.failingRequests = offline ? 0 : _offline;
            auth.failingRequests = offline ? 0 : _offline;
            if (offline) reload();
          },
        ),
      ],
    );
  }
}
