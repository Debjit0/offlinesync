import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/visit.dart';
import '../../repositories/visits.dart';
import '../../services/sync.dart';

sealed class TodayEvent {}

class RefreshToday extends TodayEvent {}

class ConnectivityChanged extends TodayEvent {
  final bool available;
  ConnectivityChanged(this.available);
}

class SaveVisit extends TodayEvent {
  final String shop, outcome, note;
  final String? photoPath;
  SaveVisit(this.shop, this.outcome, this.note, {this.photoPath});
}

class SyncChanged extends TodayEvent {}

class TodayState {
  final List<Visit> visits;
  final bool loading, online, error, saveError;
  final String? syncingId;
  final DateTime? date;
  final int saveToken;
  const TodayState({
    this.visits = const [],
    this.loading = true,
    this.online = false,
    this.error = false,
    this.saveError = false,
    this.syncingId,
    this.date,
    this.saveToken = 0,
  });
  TodayState copy({
    List<Visit>? visits,
    bool? loading,
    bool? online,
    bool? error,
    bool? saveError,
    String? syncingId,
    bool clearSync = false,
    DateTime? date,
    int? saveToken,
  }) => TodayState(
    visits: visits ?? this.visits,
    loading: loading ?? this.loading,
    online: online ?? this.online,
    error: error ?? this.error,
    saveError: saveError ?? this.saveError,
    syncingId: clearSync ? null : (syncingId ?? this.syncingId),
    date: date ?? this.date,
    saveToken: saveToken ?? this.saveToken,
  );
}

class TodayBloc extends Bloc<TodayEvent, TodayState> {
  final Visits store;
  final Connectivity connectivity;
  late final VisitSync sync;
  StreamSubscription<List<ConnectivityResult>>? subscription;
  Timer? timer;
  bool running = false;
  TodayBloc(this.store, {Connectivity? connectivity})
    : connectivity = connectivity ?? Connectivity(),
      super(const TodayState()) {
    sync = VisitSync(store, LocalEndpoint().send);
    on<RefreshToday>((e, emit) => _refresh(emit));
    on<ConnectivityChanged>((e, emit) => _network(e, emit));
    on<SaveVisit>((e, emit) => _save(e, emit));
    on<SyncChanged>(
      (e, emit) => emit(
        state.copy(syncingId: sync.active, clearSync: sync.active == null),
      ),
    );
    subscription = this.connectivity.onConnectivityChanged.listen(
      (results) => add(
        ConnectivityChanged(results.any((r) => r != ConnectivityResult.none)),
      ),
    );
    this.connectivity
        .checkConnectivity()
        .then(
          (results) => add(
            ConnectivityChanged(
              results.any((r) => r != ConnectivityResult.none),
            ),
          ),
        )
        .catchError((_) => add(ConnectivityChanged(false)));
    timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => add(RefreshToday()),
    );
    add(RefreshToday());
  }
  Future<void> _refresh(Emitter<TodayState> emit) async {
    if (running) return;
    running = true;
    try {
      final now = DateTime.now();
      final rows = await store.today(now);
      emit(state.copy(visits: rows, loading: false, error: false, date: now));
      if (state.online) await sync.run(changed: () => add(SyncChanged()));
      final fresh = await store.today(DateTime.now());
      emit(
        state.copy(
          visits: fresh,
          syncingId: sync.active,
          clearSync: sync.active == null,
        ),
      );
    } catch (_) {
      emit(state.copy(loading: false, error: true));
    } finally {
      running = false;
    }
  }

  Future<void> _network(ConnectivityChanged e, Emitter<TodayState> emit) async {
    if (e.available == state.online) return;
    if (e.available) {
      await store.makeDueNow();
      emit(state.copy(online: true));
      await _refresh(emit);
    } else {
      emit(state.copy(online: false, syncingId: null, clearSync: true));
    }
  }

  Future<void> _save(SaveVisit e, Emitter<TodayState> emit) async {
    try {
      await store.add(e.shop, e.outcome, e.note, DateTime.now(), e.photoPath);
      emit(state.copy(saveToken: state.saveToken + 1, saveError: false));
      await _refresh(emit);
    } catch (_) {
      emit(state.copy(saveError: true));
    }
  }

  @override
  Future<void> close() async {
    timer?.cancel();
    await subscription?.cancel();
    return super.close();
  }
}
