import 'package:drift/drift.dart';

import '../../domain/food_memory.dart';
import '../../domain/photo_reading.dart' show unpackPhoto;
import '../../services/photo_service.dart' show photoReader;
import '../db/database.dart';

/// Свои продукты человека из дневников и прочитанных этикеток. Своей таблицы у них нет. Скрытое
/// сюда не идёт даже открытым.
class FoodRepository {
  FoodRepository(this._db);

  final AppDatabase _db;

  static const _alive = 'items.deleted_at IS NULL AND (items.folder_id IS NULL OR items.folder_id NOT IN (SELECT id FROM folders WHERE hidden = 1))';
  // дневник узнаётся по калориям. LIKE не знает заглавной кириллицы, поэтому слова без первой
  // буквы: «Ккал» в шапке таблицы и «Калории» иначе не нашлись бы
  static const _diary = "(items.body LIKE '%кал%' OR items.body LIKE '%алор%' OR items.body LIKE '%kcal%' OR items.body LIKE '%alor%')";

  /// Свежих дневников хватает: чем человек питался два года назад, ему уже не поможет.
  static const _notes = 200;

  Future<FoodMemory> memory() async {
    final diaries = await _db
        .customSelect('SELECT items.body AS body, items.created_at AS at, items.updated_at AS edited FROM items WHERE $_alive AND $_diary ORDER BY items.updated_at DESC LIMIT $_notes', readsFrom: {_db.items, _db.folders})
        .get();
    final photos = await _db
        .customSelect(
          'SELECT runs.error AS said, items.created_at AS at FROM extractor_runs runs JOIN items ON items.id = runs.item_id WHERE runs.extractor = ? AND $_alive ORDER BY items.created_at DESC LIMIT $_notes',
          variables: [Variable.withString(photoReader)],
          readsFrom: {_db.items, _db.folders, _db.extractorRuns},
        )
        .get();
    return FoodMemory.of(
      labels: [
        for (final row in photos)
          for (final food in unpackPhoto(row.readNullable<String>('said'))?.food ?? const []) (food: food, at: row.read<DateTime>('at')),
      ],
      lines: [for (final row in diaries) ...diaryLines(row.read<String>('body'), written: row.read<DateTime>('at'), edited: row.read<DateTime>('edited'))],
    );
  }

  /// Свежие продукты после каждой правки дневника и прочитанного фото.
  Stream<FoodMemory> watch() => _db
      .customSelect(
        "SELECT count(*) AS n, max(items.updated_at) AS last, total(length(items.body)) AS size, (SELECT total(length(error)) FROM extractor_runs WHERE extractor = '$photoReader') AS photos FROM items WHERE $_alive AND $_diary",
        readsFrom: {_db.items, _db.folders, _db.extractorRuns},
      )
      .watchSingle()
      .asyncMap((_) => memory());
}
