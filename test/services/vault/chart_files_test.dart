import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stowa/data/db/database.dart';
import 'package:stowa/data/repositories/measures_repository.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/models.dart';
import 'package:stowa/domain/vault_note.dart';
import 'package:stowa/services/vault/chart_files.dart';
import 'package:stowa/services/vault/vault_writer.dart';

void main() {
  late AppDatabase db;
  late Directory root;
  final now = DateTime(2026, 12, 22, 10);
  const spec = ChartSpec(kind: ChartKind.line, of: 'weight', unit: 'kg', goal: 80, lang: 'ru');

  setUp(() async {
    db = AppDatabase.memory();
    root = Directory.systemTemp.createTempSync('stowa_charts');
    await db.into(db.folders).insert(FoldersCompanion.insert(id: 'secret', name: 'Тайное', icon: 'lock', shape: 'pill', hidden: const Value(true)));
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> note(String id, String body, {String? title, String? folder, DateTime? at}) => db
      .into(db.items)
      .insert(ItemsCompanion.insert(id: id, kind: ItemKind.note, title: title ?? body, body: Value(body), folderId: Value(folder), createdAt: at ?? now, updatedAt: at ?? now));
  Future<List<String>> tasks() async => [for (final row in await db.select(db.vaultQueue).get()) if (row.target.startsWith('item:')) row.target];
  MeasuresRepository measures() => MeasuresRepository(db);
  VaultWriter writer() => VaultWriter(db, root: root, clock: () => now);
  String file() => File(p.join(root.path, 'Вес.md')).readAsStringSync();

  test('записи — из живых заметок, скрытое и удалённое не идёт, правка видна', () async {
    await note('a', 'вес 90', at: DateTime(2026, 11, 1));
    await note('b', 'вес 85');
    await note('h', 'вес 70', folder: 'secret');
    expect({for (final one in await measures().all()) one.value}, {90.0, 85.0});
    await (db.update(db.items)..where((t) => t.id.equals('b'))).write(ItemsCompanion(body: const Value('вес 84'), updatedAt: Value(now.add(const Duration(minutes: 1)))));
    expect({for (final one in await measures().all()) one.value}, {90.0, 84.0});
    await (db.update(db.items)..where((t) => t.id.equals('a'))).write(ItemsCompanion(deletedAt: Value(now)));
    expect({for (final one in await measures().all()) one.value}, {84.0});
  });

  test('поток отдаёт новую запись сам', () async {
    await note('a', 'вес 90');
    final seen = <int>[];
    final sub = measures().watch().listen((all) => seen.add(all.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await note('b', 'вес 85');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await sub.cancel();
    expect(seen.last, 2);
  });

  test('файл графика несёт числа, а заметка — только настройку; обратно читается как была', () async {
    await note('c', 'Моё\n\n${chartBlock(spec)}', title: 'Вес');
    await note('a', 'вес 90', at: DateTime(2026, 11, 1));
    await writer().drain();
    expect(file(), contains('line [90]'));
    expect(file(), contains('line [80]'));
    expect(readVaultNote(file(), fileName: 'Вес.md', fileModified: now).body, 'Моё\n\n${chartBlock(spec)}');
    expect((await (db.select(db.items)..where((t) => t.id.equals('c'))).getSingle()).body, isNot(contains('xychart')));
  });

  test('новый вес переписывает файл графика, не правя заметку; без перемен очередь молчит', () async {
    await note('c', chartBlock(spec), title: 'Вес');
    await note('a', 'вес 90', at: DateTime(2026, 11, 1));
    final files = ChartFiles(db);
    await files.refresh(await measures().all());
    await writer().drain();
    expect(await files.refresh(await measures().all()), 0);

    await note('b', 'вес 84,5');
    await note('x', 'купить хлеб');
    expect(await files.refresh(await measures().all()), 1);
    expect(await tasks(), contains('item:c'));
    await writer().drain();
    expect(file(), contains('line [90, 84.5]'));
    final chart = await (db.select(db.items)..where((t) => t.id.equals('c'))).getSingle();
    expect(chart.updatedAt, now);
    expect(await db.select(db.noteVersions).get(), isEmpty);
    expect(await files.refresh(await measures().all()), 0);
  });
}
