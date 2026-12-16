import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart';

import '../dependencies.dart';
import 'my_requests_screen.dart';

/// Detalj jednog zahteva na adresi /requests/:id, iz lokalne baze, pa radi i bez mreže.
/// Radnje idu kroz isti [FieldRequestsBloc] kao lista: beleže se u red i prikazuju privremeno.
class RequestDetailScreen extends StatelessWidget {
  const RequestDetailScreen({super.key, required this.id});

  final WashRequestId id;

  @override
  Widget build(BuildContext context) {
    final field = context.read<FieldRequestsBloc>();
    return BlocBuilder<FieldRequestDetailBloc, FieldRequestDetailState>(
      builder: (context, state) => switch (state) {
        FieldRequestDetailLoaded(:final request) => BlocBuilder<FieldRequestsBloc, FieldRequestsState>(
          builder: (context, list) {
            final ready = list is FieldRequestsReady ? list : null;
            final user = context.read<User>();
            final now = context.read<AppDependencies>().clock.now();
            final allowed = ready == null || ready.busyId != null
                ? const <WashChangeKind>{}
                : availableWashChanges(user, request, now);
            VoidCallback? action(WashChangeKind kind) => !allowed.contains(kind)
                ? null
                : kind == WashChangeKind.cancel
                ? () => confirmCancellation(context, request)
                : () => field.add(FieldChangeRequested(request, kind));
            return _DetailBody(
              request: request,
              connection: ready,
              washerLate: isWasherLate(request, now: now),
              pending: ready?.pending.contains(request.id) ?? false,
              busy: ready?.busyId == request.id,
              rejected: [...?ready?.rejected.where((item) => item.change.requestId == request.id)],
              onAcknowledge: (key) => field.add(FieldRejectionAcknowledged(key)),
              onStart: action(WashChangeKind.start),
              onComplete: action(WashChangeKind.complete),
              onCancel: action(WashChangeKind.cancel),
              onRefresh: () async => field.add(const FieldRequestsRefreshRequested()),
            );
          },
        ),
        FieldRequestDetailLoading() => Scaffold(
          appBar: AppBar(title: const Text('Zahtev')),
          body: const Center(child: CircularProgressIndicator()),
        ),
        FieldRequestDetailUnavailable() => Scaffold(
          appBar: AppBar(title: const Text('Zahtev')),
          body: const Center(child: EmptyView(title: 'Zahtev nije pronađen ili nije dostupan.')),
        ),
        FieldRequestDetailFailure(:final cause) => Scaffold(
          appBar: AppBar(title: const Text('Zahtev')),
          body: Center(
            child: SingleChildScrollView(
              child: FailureView(
                message: failureMessage(cause),
                onRetry: () => field.add(const FieldRequestsRefreshRequested()),
              ),
            ),
          ),
        ),
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.request,
    required this.onRefresh,
    required this.onAcknowledge,
    this.onStart,
    this.onComplete,
    this.onCancel,
    this.washerLate = false,
    this.pending = false,
    this.busy = false,
    this.rejected = const [],
    this.connection,
  });

  final WashRequest request;

  /// Stanje liste, za isti prikaz veze kao na listi; `null` dok lista nije spremna.
  final FieldRequestsReady? connection;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool washerLate;
  final bool pending;
  final bool busy;
  final List<FieldRejection> rejected;
  final void Function(String key) onAcknowledge;
  final Future<void> Function() onRefresh;

  /// Šta se desilo zahtevu, po stanju. Bez `default`: novo stanje traži red i ovde.
  _Row? _statusRow(WashStatus status) => switch (status) {
    Submitted() => null,
    Accepted(:final at) => _Row(Icons.person_pin_circle_outlined, 'Perač dodeljen', formatDateAndTime(at)),
    InProgress(:final arrivedAt) => _Row(Icons.water_drop_outlined, 'Perač stigao', 'U ${formatTime(arrivedAt)}'),
    Completed(:final finishedAt) => _Row(Icons.check_circle_outline, 'Završeno', formatDateAndTime(finishedAt)),
    Cancelled(:final reason, :final at) => _Row(Icons.cancel_outlined, 'Otkazano ${formatDateAndTime(at)}', reason),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final slot = request.slot;
    final note = request.note;
    final statusRow = _statusRow(request.status);
    final rows = [
      _Row(request.vehicle.type.icon, 'Vozilo', '${request.vehicle.type.label}, ${request.vehicle.plate.value}'),
      _Row(request.tier.icon, 'Usluga', request.tier.label),
      _Row(Icons.place_outlined, 'Adresa', request.address.text),
      _Row(Icons.schedule_outlined, 'Trajanje', '${formatDuration(slot.duration)}, do ${formatTime(slot.end)}'),
      if (note != null) _Row(Icons.notes_outlined, 'Napomena', note.text),
      ?statusRow,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Zahtev za pranje')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(CarWashTheme.gutter, 4, CarWashTheme.gutter, 24),
              children: [
                if (connection case final ready?)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: ConnectionStatus(ready)),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(formatTime(slot.start), style: theme.textTheme.displaySmall),
                                  ),
                                  Text(
                                    formatDate(slot.start),
                                    style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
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
                        if (request.status.step != null) ...[
                          const SizedBox(height: 20),
                          WashProgress(status: request.status),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Ukupno',
                                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                            Text(formatPrice(request.price.priceRsd), style: theme.textTheme.headlineSmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                for (final rejection in rejected) ...[
                  const SizedBox(height: 12),
                  RejectionBanner(rejection: rejection, onAcknowledge: () => onAcknowledge(rejection.key)),
                ],
                if (washerLate) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(CarWashTheme.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: scheme.onErrorContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Perač kasni više od ${washerLateAfter.inMinutes} min. Možete otkazati bez penala.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SectionHeader('Detalji'),
                Card(
                  child: Column(
                    children: [
                      for (final (index, row) in rows.indexed) ...[if (index > 0) const Divider(indent: 76), row],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _actions(scheme),
    );
  }

  Widget? _actions(ColorScheme scheme) {
    final Widget button;
    if (busy) {
      button = const FilledButton(
        onPressed: null,
        child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    } else if (onStart case final start?) {
      button = FilledButton.icon(
        onPressed: start,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Započni pranje'),
      );
    } else if (onComplete case final complete?) {
      button = FilledButton.icon(
        onPressed: complete,
        icon: const Icon(Icons.check),
        label: const Text('Završi pranje'),
      );
    } else if (onCancel case final cancel?) {
      button = OutlinedButton.icon(
        onPressed: cancel,
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.error,
          side: BorderSide(color: scheme.error.withValues(alpha: 0.4), width: 1.5),
        ),
        icon: const Icon(Icons.close),
        label: const Text('Otkaži zahtev'),
      );
    } else {
      return null;
    }
    return SafeArea(minimum: const EdgeInsets.fromLTRB(CarWashTheme.gutter, 8, CarWashTheme.gutter, 16), child: button);
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            IconBubble(icon),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 2),
                  Text(value, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
