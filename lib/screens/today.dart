import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/today/today_bloc.dart';
import '../models/visit.dart';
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
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: const Icon(Icons.storefront_outlined),
          titleSpacing: 0,
          title: const Text(
            'Fieldnotes',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  state.online ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: state.online ? Colors.green : Colors.deepOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xff074f46),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          MaterialLocalizations.of(context)
                              .formatFullDate(state.date ?? DateTime.now()),
                          style: const TextStyle(color: Color(0xffbcdfd4)),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Today's visits",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '${rows.length} logged   ·   $count synced',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: rows.isEmpty ? 0 : count / rows.length,
                          color: const Color(0xffc1f59c),
                          backgroundColor: Colors.white24,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Card(
                    elevation: 0,
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Tester note: Turn off Wi-Fi and mobile data to try offline mode. Fieldnotes listens for connectivity changes and will resume syncing when a network is available.',
                      ),
                    ),
                  ),
                  if (state.error)
                    const Text('Local storage unavailable. Retrying…'),
                  if (!state.online)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Offline. Visits are saved on this device and will sync when a network is available.',
                      ),
                    ),
                  if (state.loading)
                    const Center(child: CircularProgressIndicator()),
                  if (!state.loading && rows.isEmpty)
                    const Column(
                      children: [
                        SizedBox(height: 48),
                        Icon(
                          Icons.assignment_outlined,
                          size: 54,
                          color: Color(0xff006653),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No visits yet today',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Log your first stop to see it here.'),
                      ],
                    ),
                  for (final Visit visit in rows)
                    VisitCard(visit, state.syncingId == visit.id),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              onPressed: () => add(bloc),
              icon: const Icon(Icons.add),
              label: const Text('Log a visit'),
            ),
          ),
        ),
      );
    },
  );
}
