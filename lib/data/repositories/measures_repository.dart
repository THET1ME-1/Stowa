import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/platform.dart';
import '../../domain/chart.dart';
import '../../domain/measures.dart';
import '../../domain/vault_note.dart' show unpackVaultProperties;
import '../db/database.dart';

typedef _Text = ({String id, String title, String body, DateTime at, DateTime edited, String? properties, String? read});

/// Прогон, в котором лежит прочитанное моделью: строка `extractor_runs` со своим именем и
/// ответом в поле `error`. Таблица едет синхронизацией в `facts/<id>.json` как есть, поэтому
/// второе устройство за прочитанное не платит, а старая версия приложения просто везёт
/// незнакомый прогон дальше. Новый столбец или вид факта она бы не приняла.
const measuresReader = 'measures_ai';
const measuresReaderVersion = 1;

/// Записи для графиков из всех заметок. В базе их нет: тексты разбираются на месте и
/// помнятся по заметке, пока её не правили. Так новый вид записей не едет синхронизацией
/// на старую версию приложения, которая его не знает.
///
/// Скрытое сюда не идёт даже открытым: числа графика лежат в файле открытым текстом.
class MeasuresRepository {
  MeasuresRepository(this._db);

  final AppDatabase _db;

  static final _memos = Expando<Map<String, ({String stamp, NoteMeasures note})>>();
  // разом разбирает один: писатель файлов и экран зовут почти вместе
  static final _busy = Expando<Future<void>>();

  static const _alive =
      'FROM items LEFT JOIN folders ON folders.id = items.folder_id '
      "LEFT JOIN extractor_runs AS runs ON runs.item_id = items.id AND runs.extractor = '$measuresReader' AND runs.version = $measuresReaderVersion "
      "WHERE items.deleted_at IS NULL AND coalesce(folders.hidden, 0) = 0 AND items.kind NOT IN ('canvas', 'base', 'drawing')";
  static const _stamp =
      "items.updated_at || '|' || items.created_at || '|' || length(items.title) || '|' || length(items.body) || '|' || coalesce(length(items.transcript), 0) || '|' || coalesce(length(items.properties), 0) || '|' || coalesce(runs.item_stamp, '')";

  Future<List<Measure>> all() async {
    final notes = await _notes();
    final found = [for (final one in notes) ...one.found];
    final bare = [for (final one in notes) ?one.bare];
    // «80 кг» без слов — вес только у того, кто за весом следит: у него есть такой график
    if (bare.isNotEmpty && (await _wanted()).contains('weight')) found.addAll(settleBare(found, bare));
    return withConsumption(withGroups(found, _groups(notes)));
  }

  /// Что показать модели: непонятые фразы о том, по чему есть графики, и траты без группы.
  /// Свежие первыми. Скрытого здесь нет.
  Future<({List<({String itemId, OpenLine line})> lines, Map<String, String> own})> unread() async {
    final wanted = await _wanted();
    if (wanted.isEmpty) return (lines: const <({String itemId, OpenLine line})>[], own: const <String, String>{});
    await _notes();
    final notes = _memos[_db]!;
    final groups = _groups([for (final one in notes.values) one.note]);
    final lines = [
      for (final entry in notes.entries)
        for (final line in entry.value.note.open)
          if (line.kinds.any(wanted.contains) && (line.label == null || !groups.containsKey(ownKey(line.label!)))) (itemId: entry.key, line: line),
    ]..sort((a, b) => b.line.at.compareTo(a.line.at));
    // название своего показателя — как его пишет человек
    final own = <String, String>{};
    for (final one in notes.values.expand((one) => one.note.found)) {
      if (wanted.contains(one.key) && one.key.startsWith('x:')) own[one.key] ??= one.label;
    }
    return (lines: lines, own: own);
  }

  /// Записать прочитанное. Заметку стёрли или спрятали, пока модель думала, — не пишется;
  /// строки, которых в тексте больше нет, забываются.
  Future<void> keep(String itemId, Map<String, LineReading> read) => _db.transaction(() async {
    final row = await _db
        .customSelect('SELECT runs.error AS read $_alive AND items.id = ?', variables: [Variable.withString(itemId)], readsFrom: {_db.items, _db.folders})
        .getSingleOrNull();
    if (row == null) return;
    final item = await (_db.select(_db.items)..where((t) => t.id.equals(itemId))).getSingle();
    final all = {...unpackReading(row.readNullable<String>('read')), ...read};
    final used = _parse([_textOf(item, packReading(all))], const {})[itemId]!.used;
    final packed = packReading({for (final entry in all.entries) if (used.contains(entry.key)) entry.key: entry.value});
    await _db.into(_db.extractorRuns).insertOnConflictUpdate(
      ExtractorRunsCompanion.insert(
        itemId: itemId,
        extractor: measuresReader,
        version: measuresReaderVersion,
        // числом: поток записей видит перемену по сумме отпечатков
        itemStamp: Value('${int.parse(lineStamp(packed).substring(0, 8), radix: 16)}'),
        error: Value(packed),
      ),
    );
    // поток записей следит за заметками, а не за всеми прогонами: их пишет каждое правило
    _db.notifyUpdates({TableUpdate.onTable(_db.items)});
  });

  // о чём есть графики: ради остального модель не зовётся
  Future<Set<String>> _wanted() async {
    final rows = await _db.customSelect("SELECT items.body AS body $_alive AND instr(items.body, '%% stowa: ') > 0", readsFrom: {_db.items, _db.folders}).get();
    final keys = {for (final row in rows) for (final chart in chartsIn(row.read<String>('body'))) currentKey(chart.of)};
    // расход считается из заправок и пробега, а о нижнем давлении говорит то же слово, что о верхнем
    return {...keys, if (keys.contains('consumption')) ...const ['fuel', 'mileage'], if (keys.contains('pressure_low')) 'pressure'};
  }

  // два устройства с одинаковыми заметками должны прийти к одному: порядок — по id заметки,
  // названная группа главнее «Прочего»
  static Map<String, String> _groups(Iterable<NoteMeasures> notes) {
    final groups = <String, String>{};
    for (final note in notes) {
      for (final entry in note.groups.entries) {
        if (groups[entry.key] == null || groups[entry.key] == 'other') groups[entry.key] = entry.value;
      }
    }
    return groups;
  }

  Future<List<NoteMeasures>> _notes() async {
    final running = _busy[_db];
    if (running != null) await running.catchError((_) {});
    await (_busy[_db] = _load().whenComplete(() => _busy[_db] = null));
    final memo = _memos[_db]!;
    return [for (final id in memo.keys.toList()..sort()) memo[id]!.note];
  }

  static _Text _textOf(Item row, String? read) =>
      (id: row.id, title: row.title, body: [row.body, ?row.transcript].join('\n'), at: row.createdAt, edited: row.updatedAt, properties: row.properties, read: read);

  Future<void> _load() async {
    final memo = _memos[_db] ??= {};
    final own = {for (final key in await _wanted()) if (key.startsWith('x:')) key};
    final asked = (own.toList()..sort()).join(' ');
    final light = await _db.customSelect('SELECT items.id AS id, $_stamp AS stamp $_alive', readsFrom: {_db.items, _db.folders}).get();
    final stamps = {for (final row in light) row.read<String>('id'): '${row.read<String>('stamp')}|$asked'};
    memo.removeWhere((id, _) => !stamps.containsKey(id));
    final fresh = [for (final entry in stamps.entries) if (memo[entry.key]?.stamp != entry.value) entry.key];
    for (var from = 0; from < fresh.length; from += 400) {
      final part = fresh.sublist(from, from + 400 > fresh.length ? fresh.length : from + 400);
      final rows = await (_db.select(_db.items)..where((t) => t.id.isIn(part))).get();
      final runs = await (_db.select(_db.extractorRuns)
            ..where((t) => t.itemId.isIn(part) & t.extractor.equals(measuresReader) & t.version.equals(measuresReaderVersion)))
          .get();
      final read = {for (final run in runs) run.itemId: run.error};
      final texts = [for (final row in rows) _textOf(row, read[row.id])];
      // первый разбор всего хранилища — в стороне от кадров; одна правка дешевле пересылки
      final parsed = texts.length > 40 && !inFlutterTest ? await aside(_job(texts, own)) : _parse(texts, own);
      for (final id in part) {
        memo[id] = (stamp: stamps[id]!, note: parsed[id] ?? const NoteMeasures());
      }
    }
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
      if (charts.length == 1 && currentKey(charts.single.of) == spec.of && charts.single.kind == spec.kind) return row.read<String>('id');
    }
    return null;
  }

  /// Записи и каждая их перемена: новая заметка, правка, удаление, скрытая папка.
  Stream<List<Measure>> watch() => _db
      .customSelect(
        'SELECT count(*) AS n, max(items.updated_at) AS last, total(length(items.body)) AS size, total(length(items.title)) AS titles, '
        'total(length(coalesce(items.transcript, items.properties, \'\'))) AS more, total(CAST(runs.item_stamp AS INTEGER)) AS read $_alive',
        readsFrom: {_db.items, _db.folders},
      )
      .watchSingle()
      .asyncMap((_) => all());
}

// замыкание для потока собирается вне класса: иначе оно потянуло бы за собой базу
Map<String, NoteMeasures> Function() _job(List<_Text> texts, Set<String> own) => () => _parse(texts, own);

Map<String, NoteMeasures> _parse(List<_Text> texts, Set<String> own) => {
  for (final one in texts)
    one.id: measuresIn(
      itemId: one.id,
      title: one.title,
      body: one.body,
      written: one.at,
      edited: one.edited,
      properties: one.properties == null ? const {} : unpackVaultProperties(one.properties),
      read: unpackReading(one.read),
      own: own,
    ),
};
