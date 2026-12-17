import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:offlinesync/repositories/visits.dart';
import 'package:offlinesync/services/sync.dart';

import 'dart:io';

void main() {
  sqfliteFfiInit();
  test(
    'retry survives restart and midnight, reuses ID and stops on success',
    () async {
      final dir = await Directory.systemTemp.createTemp();
      final path = '${dir.path}/test.db';
      var store = await Visits.open(databaseFactoryFfi, path);
      addTearDown(() async {
        await store.db.close();
        await dir.delete(recursive: true);
      });
      var now = DateTime(2026, 1, 1, 23, 59, 58);
      await store.add('Market', 'Closed', 'Return', now);
      final ids = <String>[];
      await VisitSync(store, (v) async {
        ids.add(v.id);
        throw Exception();
      }, now: () => now).run();
      await store.db.close();
      store = await Visits.open(databaseFactoryFfi, path);
      expect((await store.today(now)).single.note, 'Return');
      final sync = VisitSync(store, (v) async {
        ids.add(v.id);
      }, now: () => now);
      now = now.add(const Duration(seconds: 4));
      expect(await store.today(now), isEmpty);
      await sync.run();
      expect(ids, hasLength(1));
      now = now.add(const Duration(seconds: 1));
      await sync.run();
      await sync.run();
      expect(ids, [ids.first, ids.first]);
    },
  );

  test('failed uploads back off then retry once without duplicates', () async {
    final store = await Visits.open(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(store.db.close);
    final time = DateTime(2026, 1, 1, 12);
    for (final shop in ['A', 'B']) {
      await store.add(shop, 'No order', '', time);
    }
    final sent = <String>[];
    var fail = true;
    final sync = VisitSync(store, (v) async {
      sent.add(v.id);
      if (fail) throw StateError('temporary endpoint failure');
    }, now: () => time);
    await sync.run();
    expect(sent, hasLength(2));
    expect((await store.today(time)).every((v) => v.attempts == 1), isTrue);
    fail = false;
    await store.makeDueNow();
    await Future.wait([sync.run(), sync.run()]);
    expect(sent, hasLength(4));
    expect(sent.toSet(), hasLength(2));
    expect((await store.today(time)).every((v) => v.synced), isTrue);
  });
}
