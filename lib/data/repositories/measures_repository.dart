import 'dart:async';

import '../../core/platform.dart';
import '../../domain/chart.dart';
import '../../domain/measures.dart';
import '../../domain/vault_note.dart' show unpackVaultProperties;
import '../db/database.dart';

typedef _Text = ({String id, String title, String body, DateTime at, String? properties});

/// Записи для графиков из всех заметок. В базе их нет: тексты разбираются на месте и
/// помнятся по заметке, пока её не правили. Так новый вид записей не едет синхронизацией
/// на старую версию приложения, которая его не знает.
///
/// Скрытое сюда не идёт даже открытым: числа графика лежат в файле открытым текстом.
class MeasuresRepository {
  MeasuresRepository(this._db);

  final AppDatabase _db;

  static final _memos = Expando<Map<String, ({String stamp, List<Measure> found})>>();
  // разом разбирает один: писатель файлов и экран зовут почти вместе
  static final _busy = Expando<Future<List<Measure>>>();

  static const _alive =
      'FROM items LEFT JOIN folders ON folders.id = items.folder_id '
      "WHERE items.deleted_at IS NULL AND coalesce(folders.hidden, 0) = 0 AND items.kind NOT IN ('canvas', 'base', 'drawing')";
  static const _stamp =
      "items.updated_at || '|' || items.created_at || '|' || length(items.title) || '|' || length(items.body) || '|' || coalesce(length(items.transcript), 0) || '|' || coalesce(length(items.properties), 0)";

  Future<List<Measure>> all() {
    final running = _busy[_db];
    if (running != null) return running.then((_) => _read(), onError: (_) => _read());
    return _read();
  }

  Future<List<Measure>> _read() => _busy[_db] = _load().whenComplete(() => _busy[_db] = null);

  Future<List<Measure>> _load() async {
    final memo = _memos[_db] ??= {};
    final light = await _db.customSelect('SELECT items.id AS id, $_stamp AS stamp $_alive', readsFrom: {_db.items, _db.folders}).get();
    final stamps = {for (final row in light) row.read<String>('id'): row.read<String>('stamp')};
    memo.removeWhere((id, _) => !stamps.containsKey(id));
    final fresh = [for (final entry in stamps.entries) if (memo[entry.key]?.stamp != entry.value) entry.key];
    for (var from = 0; from < fresh.length; from += 400) {
      final part = fresh.sublist(from, from + 400 > fresh.length ? fresh.length : from + 400);
      final rows = await (_db.select(_db.items)..where((t) => t.id.isIn(part))).get();
      final texts = <_Text>[
        for (final row in rows) (id: row.id, title: row.title, body: [row.body, ?row.transcript].join('\n'), at: row.createdAt, properties: row.properties),
      ];
      // первый разбор всего хранилища — в стороне от кадров; одна правка дешевле пересылки
      final parsed = texts.length > 40 && !inFlutterTest ? await aside(_job(texts)) : _parse(texts);
      for (final id in part) {
        memo[id] = (stamp: stamps[id]!, found: parsed[id] ?? const []);
      }
    }
    return [for (final one in memo.values) ...one.found];
  }

  /// Папка, где лежит больше половины записей показателя: туда же ляжет и его график.
  Future<String?> homeOf(String key) async {
    final ids = {for (final one in await all()) if (one.key == key) one.itemId};
    if (ids.isEmpty) return null;
    final counts = <String, int>{};
    // самых свежих записей хватает, а список номеров запроса не бесконечен
    for (final row in await (_db.select(_db.items)..where((t) => t.id.isIn(ids.take(400)))).get()) {
      if (row.folderId case final folder?) counts[folder] = (counts[folder] ?? 0) + 1;
    }
    for (final entry in counts.entries) {
      if (entry.value * 2 > (ids.length > 400 ? 400 : ids.length)) return entry.key;
    }
    return null;
  }

  /// Заметка, где такой график уже есть: вторую такую же не заводим.
  Future<String?> noteWith(ChartSpec spec) async {
    final rows = await _db
        .customSelect("SELECT items.id AS id, items.body AS body $_alive AND instr(items.body, '%% stowa: ') > 0 ORDER BY items.created_at DESC", readsFrom: {_db.items, _db.folders})
        .get();
    for (final row in rows) {
      final charts = chartsIn(row.read<String>('body'));
      if (charts.length == 1 && charts.single.of == spec.of && charts.single.kind == spec.kind) return row.read<String>('id');
    }
    return null;
  }

  /// Записи и каждая их перемена: новая заметка, правка, удаление, скрытая папка.
  Stream<List<Measure>> watch() => _db
      .customSelect(
        'SELECT count(*) AS n, max(items.updated_at) AS last, total(length(items.body)) AS size, total(length(items.title)) AS titles, '
        'total(length(coalesce(items.transcript, items.properties, \'\'))) AS more $_alive',
        readsFrom: {_db.items, _db.folders},
      )
      .watchSingle()
      .asyncMap((_) => all());
}

// замыкание для потока собирается вне класса: иначе оно потянуло бы за собой базу
Map<String, List<Measure>> Function() _job(List<_Text> texts) => () => _parse(texts);

Map<String, List<Measure>> _parse(List<_Text> texts) => {
  for (final one in texts)
    one.id: measuresOf(itemId: one.id, title: one.title, body: one.body, written: one.at, properties: one.properties == null ? const {} : unpackVaultProperties(one.properties)),
};
