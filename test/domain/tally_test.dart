import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/question_cue.dart';
import 'package:stowa/domain/tally.dart';

// Ответ на вопрос вместо новой заметки (22.12.2026, хозяин: «сделать универсальнее? Умнее»)
void main() {
  final now = DateTime(2026, 12, 22, 18); // вторник

  final all = [
    for (final (index, (day, text)) in const [
      ('2026-12-22', 'такси 120 лей\nспал 6 часов\nСъел обед 450 ккал'),
      ('2026-12-21', 'такси 80 лей, кофе 45 лей\nспал 8 часов\nобед 700 ккал, ужин 600 ккал'),
      ('2026-12-10', 'вес 81\nбег 5 км\nбензин 900 лей\nтакси 10 евро'),
      ('2026-12-02', 'вес 82,5\nпробежал 7 км\nйога 40 минут\nнастроение: 7'),
      ('2026-11-20', 'вес 84\nтакси 200 лей\nнастроение: 5'),
      ('2025-12-15', 'вес 90\nцель 78\nштраф 500 лей'),
    ].indexed)
      ...measuresOf(itemId: 'n$index', title: '', body: text, written: DateTime.parse(day)),
  ];
  final own = {for (final one in all) if (one.key.startsWith('x:')) one.key};

  final spent = {for (final one in all) if (one.key == 'money') ownKey(one.label)};

  Tally? cue(String text) => questionCue(text, now: now, ownKeys: own, spentOn: spent);
  // «ответ единица [ещё ответ]» — коротко для сверки
  String? short(String text) {
    final asked = cue(text);
    if (asked == null) return null;
    final got = tallyOf(asked, all, now: now);
    if (got == null) return 'нет';
    String n(double value) => value == value.roundToDouble() ? '${value.round()}' : value.toStringAsFixed(1);
    if (asked.how == TallyHow.when) return '${got.at!.day}.${got.at!.month}';
    return [for (final (value, unit) in got.values) '${n(value)}${unit == null ? '' : ' $unit'}'].join(' + ');
  }

  test('траты: группа, слово, период и другая валюта отдельно', () {
    expect(short('сколько потратил на такси за месяц'), '200 MDL + 10 EUR');
    expect(short('Сколько ушло на транспорт за месяц?'), '1100 MDL + 10 EUR');
    expect(short('сколько я потратил на кофе'), '45 MDL');
    expect(short('сколько потратил вчера'), '125 MDL');
    expect(short('траты в ноябре сколько'), '200 MDL');
    // группы у штрафа нет, но слово человек уже записывал
    expect(short('сколько потратил на штрафы'), '500 MDL');
    expect(short('сколько в среднем трачу в день за последние 2 дня'), '122.5 MDL');
  });

  test('вес: последний, наибольший, наименьший и тогда', () {
    expect(short('сколько я вешу'), '81 kg');
    expect(short('какой у меня вес'), '81 kg');
    expect(short('максимальный вес за всё время'), '90 kg');
    expect(short('самый маленький вес в этом году'), '81 kg');
    expect(short('сколько я весил год назад'), '90 kg');
    expect(short('сколько весил месяц назад'), '84 kg');
  });

  test('сон — средний, калории — суммой дня', () {
    expect(short('сколько я спал вчера'), '8 h');
    expect(short('средний сон за неделю'), '7 h');
    expect(short('сколько калорий съел вчера'), '1300 kcal');
    expect(short('сколько калорий за неделю'), '1750 kcal');
    expect(short('сколько калорий в среднем в день за неделю'), '875 kcal');
    expect(short('сколько съел сегодня'), '450 kcal');
  });

  test('тренировки: когда, сколько раз и сколько километров', () {
    expect(short('когда последний раз бегал'), '10.12');
    expect(short('когда я бегал'), '10.12');
    expect(short('сколько раз бегал в декабре'), '2');
    expect(short('сколько пробежал в декабре'), '12 km');
    expect(short('сколько тренировок за месяц'), '3');
  });

  test('своё — только то, что уже записывают', () {
    expect(short('среднее настроение'), '6');
    expect(cue('средняя карма'), isNull);
  });

  test('записей за период нет — ответа нет', () {
    expect(short('сколько потратил в марте'), 'нет');
  });

  // лучше промолчать, чем ответить не на то
  test('не вопрос к записям', () {
    for (final text in [
      'сколько стоит кофе', 'сколько лет Феде', 'когда менял масло', 'когда день рождения', 'сколько', 'вес', 'средний', 'такси 120', 'сколько потратил Федя', //
      'сколько потратил на ремонт дачи', 'купить весы', 'когда', 'какой фильм посмотреть', 'последний вес', 'сколько будет 5 + 5', 'сколько потратил на такси и кофе',
    ]) {
      expect(cue(text), isNull, reason: text);
    }
  });

  test('семь языков', () {
    for (final (text, how, of) in const [
      ('скільки витратив на таксі за місяць', TallyHow.sum, 'money'), ('how much did I spend on taxi this month', TallyHow.sum, 'money'), ('cât am cheltuit pe taxi luna asta', TallyHow.sum, 'money'), //
      ('ile wydałem na taxi w tym miesiącu', TallyHow.sum, 'money'), ('wie viel habe ich diesen Monat für Taxi ausgegeben', TallyHow.sum, 'money'), ('cuánto gasté en taxi este mes', TallyHow.sum, 'money'),
      ('середній сон за тиждень', TallyHow.average, 'sleep'), ('average sleep last week', TallyHow.average, 'sleep'), ('somn mediu săptămâna trecută', TallyHow.average, 'sleep'), ('średni sen w zeszłym tygodniu', TallyHow.average, 'sleep'),
      ('durchschnittlicher Schlaf letzte Woche', TallyHow.average, 'sleep'), ('sueño promedio la semana pasada', TallyHow.average, 'sleep'),
      ('яка моя вага', TallyHow.last, 'weight'), ('what is my weight', TallyHow.last, 'weight'), ('how much do I weigh', TallyHow.last, 'weight'), ('care e greutatea mea', TallyHow.last, 'weight'), ('jaka jest moja waga', TallyHow.last, 'weight'),
      ('wie viel wiege ich', TallyHow.last, 'weight'), ('cuál es mi peso', TallyHow.last, 'weight'),
      ('коли я бігав', TallyHow.when, 'workout'), ('when did I last run', TallyHow.when, 'workout'), ('când am alergat ultima oară', TallyHow.when, 'workout'), ('kiedy ostatni raz biegałem', TallyHow.when, 'workout'),
      ('wann bin ich zuletzt gelaufen', TallyHow.when, 'workout'), ('cuándo corrí por última vez', TallyHow.when, 'workout'),
      ('максимальна вага', TallyHow.max, 'weight'), ('highest weight', TallyHow.max, 'weight'), ('greutatea maximă', TallyHow.max, 'weight'), ('najwyższa waga', TallyHow.max, 'weight'), ('höchstes Gewicht', TallyHow.max, 'weight'), ('peso máximo', TallyHow.max, 'weight'),
    ]) {
      final got = cue(text);
      expect((got?.how, got?.of), (how, of), reason: text);
      if (of == 'money') expect(got!.word ?? got.group, isNotNull, reason: text);
    }
    for (final (text, how, of) in const [
      ('сколько воды выпил сегодня', TallyHow.sum, 'water'), ('how much water did I drink today', TallyHow.sum, 'water'), ('сколько заработал в ноябре', TallyHow.sum, 'income'), ('how much did I earn in november', TallyHow.sum, 'income'), //
      ('когда я последний раз взвешивался', TallyHow.when, 'weight'), ('how many times did I run in november', TallyHow.count, 'workout'), ('скільки кроків за тиждень', TallyHow.sum, 'steps'), ('ile kroków wczoraj', TallyHow.sum, 'steps'),
      ('wie viele Schritte gestern', TallyHow.sum, 'steps'), ('cuántos pasos ayer', TallyHow.sum, 'steps'), ('câți pași ieri', TallyHow.sum, 'steps'), ("What's my average sleep this month?", TallyHow.average, 'sleep'),
    ]) {
      expect((cue(text)?.how, cue(text)?.of), (how, of), reason: text);
    }
    // период понят на каждом языке
    for (final text in ['how much did I spend this month', 'cât am cheltuit luna asta', 'ile wydałem w tym miesiącu', 'wie viel habe ich diesen Monat ausgegeben', 'cuánto gasté este mes', 'скільки витратив цього місяця']) {
      expect(cue(text)?.from, DateTime(2026, 12), reason: text);
    }
  });
}
