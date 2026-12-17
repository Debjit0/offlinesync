import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/today/today_bloc.dart';

import '../repositories/visits.dart';
import '../widgets/visit_card.dart';
import 'log_visit.dart';

class Today extends StatelessWidget {
  final Visits store;
  const Today(this.store, {super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => TodayBloc(store), child: const _TodayView());
}

class _TodayView extends StatefulWidget {
  const _TodayView();
  @override
  State<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<_TodayView> {
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onResume: () => context.read<TodayBloc>().add(RefreshToday()),
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<void> add(TodayBloc bloc) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LogVisit((shop, outcome, note, photoPath) async {
          bloc.add(SaveVisit(shop, outcome, note, photoPath: photoPath));
        }),
      ),
    );
    if (saved == true && mounted) bloc.add(RefreshToday());
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<TodayBloc, TodayState>(
    builder: (context, state) {
      final bloc = context.read<TodayBloc>();
      final rows = state.visits;
      final count = rows.where((v) => v.synced).length;
      final pending = rows.length - count;
      final theme = Theme.of(context);
      final green = theme.colorScheme.primary;
      final date = MaterialLocalizations.of(context)
          .formatFullDate(state.date ?? DateTime.now());
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Fieldnotes',
                          style: TextStyle(
                            color: green,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        state.online
                            ? Icons.cloud_done_outlined
                            : Icons.cloud_off_outlined,
                        size: 17,
                        color: state.online ? green : const Color(0xff85551c),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.online ? 'Online' : 'Offline',
                        style: theme.textTheme.bodySmall,
                      ),
                      IconButton(
                        tooltip: 'How to test offline sync',
                        icon: const Icon(Icons.info_outline, size: 20),
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (dialog) => AlertDialog(
                            title: const Text('Try offline sync'),
                            content: const Text(
                              'Turn off Wi-Fi and mobile data, then log a visit. It’ll show up as Pending.\n\nTurn either connection back on. Fieldnotes uses connectivity_plus to listen for network changes and resume syncing automatically.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialog),
                                child: const Text('Got it'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    date,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xff63695f),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Today’s visits",
                    style: TextStyle(
                      fontFamily: theme.platform == TargetPlatform.android
                          ? 'serif'
                          : 'Georgia',
                      fontSize: 34,
                      letterSpacing: -0.8,
                      color: const Color(0xff202c24),
                    ),
                  ),
                  if (rows.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      "${rows.length} ${rows.length == 1 ? 'visit' : 'visits'}  ·  ${pending == 0 ? 'All synced' : '$pending waiting to sync'}",
                      style: TextStyle(color: green),
                    ),
                  ],
                  const SizedBox(height: 22),
                  const Divider(height: 1),
                  if (state.error)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('Can’t load visits right now. Trying again…'),
                    )
                  else if (state.loading)
                    const LinearProgressIndicator()
                  else if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 46),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'No visits yet',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'After your first stop, tap “Log a visit” to add it here.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xff62675e),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final visit in rows)
                    VisitCard(visit, state.syncingId == visit.id),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!state.online)
                const Padding(
                  padding: EdgeInsets.fromLTRB(22, 8, 22, 0),
                  child: Text(
                    'Visits stay on your phone until you reconnect.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                  child: FilledButton.icon(
                    onPressed: () => add(bloc),
                    icon: const Icon(Icons.add),
                    label: const Text('Log a visit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
