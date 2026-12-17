import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../dependencies.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final signedOut = state is AuthSignedOut ? state : const AuthSignedOut();
            return LoginForm(
              title: 'CarWash & Go',
              subtitle: 'Prijavite se kao klijent ili perač.',
              submitting: signedOut.submitting,
              error: signedOut.notice?.messageFor(ClientApplication.mobile),
              onSubmit: (username, password) =>
                  context.read<AuthBloc>().add(AuthLoginSubmitted(username: username, password: password)),
              footer: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _WaitingChanges(),
                  TextButton.icon(
                    onPressed: () => context.push('/prices'),
                    icon: const Icon(Icons.sell_outlined),
                    label: const Text('Cenovnik'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Posle odjave bez mreže neposlate izmene ostaju na uređaju i čekaju da se isti nalog ponovo prijavi.
class _WaitingChanges extends StatefulWidget {
  const _WaitingChanges();

  @override
  State<_WaitingChanges> createState() => _WaitingChangesState();
}

class _WaitingChangesState extends State<_WaitingChanges> {
  late final Stream<List<({String username, int waiting})>> _owners = context
      .read<AppDependencies>()
      .store
      .watchWaitingOwners();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder(
      stream: _owners,
      builder: (context, snapshot) {
        final owners = snapshot.data ?? const [];
        if (owners.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(CarWashTheme.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_upload_outlined, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    [
                      'Uređaj je odjavljen.',
                      for (final owner in owners)
                        '${waitingChanges(owner.waiting)} naloga „${owner.username}“ čeka da se taj nalog ponovo '
                            'prijavi.',
                    ].join(' '),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String waitingChanges(int count) => count == 1 ? '1 neposlata izmena' : '$count neposlatih izmena';
