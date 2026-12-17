import 'dart:math';

import '../models/visit.dart';
import '../repositories/visits.dart';

class LocalEndpoint {
  final Map<String, Visit> received = {};
  Future<void> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    received[visit.id] = visit;
  }
}

class VisitSync {
  final Visits store;
  final Future<void> Function(Visit) send;
  final DateTime Function() now;
  VisitSync(this.store, this.send, {this.now = DateTime.now});
  bool _running = false;
  String? active;

  Future<void> run({void Function()? changed}) async {
    if (_running) return;
    _running = true;
    try {
      for (final visit in await store.due(now())) {
        active = visit.id;
        changed?.call();
        try {
          await send(visit).timeout(const Duration(seconds: 10));
        } catch (_) {
          final delay = min(300, 5 << min(visit.attempts, 6));
          await store.update(visit.id, {
            'attempts': visit.attempts + 1,
            'due': now().add(Duration(seconds: delay)).millisecondsSinceEpoch,
          });
          continue;
        }
        await store.update(visit.id, {'synced': now().millisecondsSinceEpoch});
      }
    } finally {
      active = null;
      _running = false;
      changed?.call();
    }
  }
}
