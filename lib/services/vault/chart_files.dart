import 'package:drift/drift.dart';

import '../../core/format/chart_words.dart';
import '../../data/db/database.dart';
import '../../data/repositories/measures_repository.dart';
import '../../domain/chart.dart';
import '../../domain/measures.dart';
import '../../domain/note_numbers.dart';

/// Текст заметки для файла: графикам дописаны числа. Без графика — как есть и без чтения базы.
Future<String> bodyWithCharts(AppDatabase db, String body) async => hasChart(body) ? _expand(body, await MeasuresRepository(db).all()) : body;

String _expand(String body, List<Measure> known) {
  final all = withNumbers(known, body);
  return expandCharts(body, all, (spec) => chartWordsFor(spec, all));
}

/// Числа графиков в файлах догоняют записи. Новая заметка «вес 84» саму заметку с графиком
/// не правит, поэтому триггеры базы её файл не перепишут: в очередь её ставит этот класс,
/// и только если числа правда стали другими.
class ChartFiles {
  ChartFiles(this._db);

  final AppDatabase _db;

  /// Что записано в файле графика, по заметке: отпечаток текста.
  static String _flag(String id) => 'chart:$id';

  Future<int> refresh(List<Measure> all) async {
    final rows = await _db.customSelect("SELECT id, body FROM items WHERE deleted_at IS NULL AND instr(body, '%% stowa: ') > 0").get();
    var queued = 0;
    for (final row in rows) {
      final (id, body) = (row.read<String>('id'), row.read<String>('body'));
      if (!hasChart(body)) continue;
      final stamp = _stampOf(_expand(body, all));
      final known = await (_db.select(_db.vaultFlags)..where((t) => t.name.equals(_flag(id)))).getSingleOrNull();
      if (known?.value == stamp) continue;
      await _db.into(_db.vaultFlags).insertOnConflictUpdate(VaultFlagsCompanion.insert(name: _flag(id), value: Value(stamp)));
      await _db.enqueueVaultItem(id);
      queued++;
    }
    return queued;
  }

  // отпечаток постоянный между запусками: hashCode строки у Dart в вебе и на телефоне разный
  static String _stampOf(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return '$hash:${text.length}';
  }
}
