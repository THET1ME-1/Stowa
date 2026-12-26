import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/reminder_leads.dart';
import 'package:stowa/domain/reminder_parser.dart';

// понедельник, 2 ноября 2026, 10:00
final now = DateTime(2026, 11, 2, 10);

List<int>? leads(String text) => parseReminder(text, now)?.leads(defaultLeads);

void expectLeads(Map<String, List<int>> cases) {
  for (final MapEntry(key: text, value: expected) in cases.entries) {
    expect(leads(text), expected, reason: text);
  }
}

void main() {
  test('событие с часом — за час и в срок', () {
    expectLeads({
      'стрижка в 12': [60, 0],
      'завтра в 10 сервис': [60, 0],
      '23 декабря 13:00 зубной': [60, 0],
      'завтра военная кафедра в 14:00': [60, 0],
      'в пятницу в 7 вечера кино': [60, 0],
      'dentist on Friday at 14:30': [60, 0],
      'morgen um 9 Uhr Friseur': [60, 0],
      'demain à 9h coiffeur': [60, 0],
    });
  });

  test('«напомни о…» — это о событии, а не о минуте звонка', () {
    expectLeads({
      'напомни о встрече завтра в 15:00': [60, 0],
      'напомни мне про стрижку в 12': [60, 0],
      'нагадай про зустріч завтра о 15:00': [60, 0],
      'remind me about the meeting tomorrow at 3 pm': [60, 0],
      'erinnere mich an den Termin morgen um 15:00': [60, 0],
      'przypomnij o spotkaniu jutro o 15:00': [60, 0],
    });
  });

  test('момент назвал сам человек — ровно в срок', () {
    expectLeads({
      'напомни в 11 про стрижку в 12': [0],
      'напомни мне в 18:00 позвонить маме': [0],
      'напомни завтра в 9 выпить таблетку': [0],
      'напоминание: завтра в 9 таблетка': [0],
      'remind me at 6 pm to call mom': [0],
      'przypomnij o 9 zadzwonić': [0],
      'через 2 часа выключить духовку': [0],
      'in 2 hours turn off the oven': [0],
      'za 2 godziny zadzwonić': [0],
    });
  });

  test('часа нет или он приблизительный — ровно в срок', () {
    expectLeads({
      'завтра купить хлеб': [0],
      'в пятницу сдать отчёт': [0],
      'вечером позвонить маме': [0],
      'после работы в магазин': [0],
      'tonight cinema': [0],
    });
  });

  test('сказано, за сколько: по-русски двадцатью способами', () {
    expectLeads({
      'стрижка в 12 напомни за час': [60],
      'стрижка в 12, напомни за 2 часа': [120],
      'стрижка в 12 напомнить за 30 минут': [30],
      'стрижка в 12 напомни за 15 мин': [15],
      'стрижка в 12 напомни за полчаса': [30],
      'стрижка в 12 напомни за полтора часа': [90],
      'напомни за час о стрижке завтра в 12': [60],
      'напомни мне за 40 минут до стрижки завтра в 12': [40],
      'завтра в 12 стрижка, напомни за час до этого': [60],
      'завтра в 12 стрижка, предупреди за час': [60],
      'завтра в 12 стрижка, скажи за час': [60],
      'экзамен 25 декабря в 9, напомни за день': [1440],
      'экзамен 25 декабря в 9, напомни за сутки': [1440],
      'экзамен 25 декабря в 9, напомни за 3 дня': [4320],
      'экзамен 25 декабря в 9, напомни за неделю': [10080],
      'экзамен 25 декабря в 9, напомни за 2 недели': [20160],
      'экзамен 25 декабря в 9, напомни за день и за час': [1440, 60],
      'экзамен 25 декабря в 9, напомни за неделю, за день и за 2 часа': [10080, 1440, 120],
      'за день до экзамена 25 декабря повторить билеты': [1440],
      'поезд завтра в 18:40, за 2 часа до выехать': [120],
      'стрижка завтра в 12, напомни за час и в срок': [60, 0],
      'стрижка завтра в 12, напомни за час заранее': [60],
    });
  });

  test('сказано, за сколько: остальные шесть языков', () {
    expectLeads({
      'стрижка завтра о 12, нагадай за годину': [60],
      'стрижка завтра о 12, нагадай за 2 години і за день': [1440, 120],
      'стрижка завтра о 12, нагадай за півгодини': [30],
      'haircut tomorrow at 12, remind me an hour before': [60],
      'haircut tomorrow at 12, remind me 2 hours earlier': [120],
      'haircut tomorrow at 12, remind me half an hour before': [30],
      'haircut tomorrow at 12, remind me 1 day and 30 minutes before': [1440, 30],
      'remind me 15 minutes before the call tomorrow at 12': [15],
      'Friseur morgen um 12 Uhr, eine Stunde vorher erinnern': [60],
      'Friseur morgen um 12 Uhr, 30 Minuten vorher': [30],
      'Friseur morgen um 12 Uhr, eine halbe Stunde vorher': [30],
      'corte de pelo mañana a las 12, avísame una hora antes': [60],
      'corte de pelo mañana a las 12, 2 días antes': [2880],
      'corte de pelo mañana a las 12, media hora antes': [30],
      'fryzjer jutro o 12, przypomnij godzinę przed': [60],
      'fryzjer jutro o 12, przypomnij 2 godziny wcześniej': [120],
      'fryzjer jutro o 12, pół godziny przed': [30],
      'tuns mâine la 12, cu o oră înainte': [60],
      'tuns mâine la 12, cu 30 de minute înainte': [30],
      'tuns mâine la 12, cu o jumătate de oră înainte': [30],
    });
  });

  test('«за 2 часа» без просьбы напомнить — просто слова', () {
    expectLeads({
      'сделать уборку за 2 часа, начать в 12': [60, 0],
      'купил билет за 3 дня, поезд завтра в 18:00': [60, 0],
      'заплатить за месяц завтра в 12': [60, 0],
    });
    // времени нет вовсе — напоминать не о чем
    expect(parseReminder('напомни за час', now), isNull);
    expect(parseReminder('пробежал 10 км за час', now), isNull);
  });

  test('время события от слов «за сколько» не меняется, в заголовок они не идут', () {
    ReminderMatch found(String text) => parseReminder(text, now)!;
    expect(found('стрижка завтра в 12, напомни за 2 часа').at, DateTime(2026, 11, 3, 12));
    expect(found('стрижка завтра в 12, напомни за 2 часа').restOf('стрижка завтра в 12, напомни за 2 часа'), 'стрижка');
    expect(found('напомни за час о стрижке завтра в 12').restOf('напомни за час о стрижке завтра в 12'), 'о стрижке');
    const english = 'haircut tomorrow at 12, remind me 2 hours before';
    expect(found(english).at, DateTime(2026, 11, 3, 12));
    expect(found(english).restOf(english), 'haircut');
    const exam = 'экзамен 25 декабря в 9, напомни за день и за час';
    expect(found(exam).at, DateTime(2026, 12, 25, 9));
    expect(found(exam).restOf(exam), 'экзамен');
  });

  test('отметки по порядку, без повторов; прошедшие отбрасываются, пусто не бывает', () {
    final at = DateTime(2026, 11, 2, 12);
    expect(leadsFor(at, [0, 60, 60], now), [60, 0]);
    // за день до сегодняшней стрижки напомнить уже нельзя
    expect(leadsFor(at, [1440, 60], now), [60]);
    // «стрижка в 12», записанная в 11:30: за час уже поздно — хотя бы в срок
    expect(leadsFor(at, [60], DateTime(2026, 11, 2, 11, 30)), [0]);
    expect(leadsFor(at, const [], now), [0]);
  });

  test('запись в базу и обратно; пустое значит «в срок»', () {
    expect(packLeads([60, 0]), '60,0');
    expect(packLeads([0]), isNull);
    expect(packLeads(const []), isNull);
    expect(unpackLeads('60,0'), [60, 0]);
    expect(unpackLeads('0,1440,60'), [1440, 60, 0]);
    expect(unpackLeads(null), [0]);
    // испорченное чужой правкой не роняет напоминание
    expect(unpackLeads('час'), [0]);
    expect(unpackLeads('-5,60'), [60]);
  });

  test('звонки: каждая отметка своим моментом, «ещё раз» — между ними', () {
    final at = DateTime(2026, 11, 3, 12);
    expect(ringsOf(at, [1440, 60, 0]), [
      (slot: 1440, at: DateTime(2026, 11, 2, 12)),
      (slot: 60, at: DateTime(2026, 11, 3, 11)),
      (slot: 0, at: at),
    ]);
    expect(ringsOf(at, [60, 0], again: DateTime(2026, 11, 3, 11, 30)).map((one) => one.at), [DateTime(2026, 11, 3, 11), DateTime(2026, 11, 3, 11, 30), at]);
    // отложил ровно до начала — второго звонка в ту же минуту нет
    expect(ringsOf(at, [60, 0], again: at), hasLength(2));
    expect(ringsOf(at, [60], again: at).last, (slot: snoozeSlot, at: at));
  });

  test('ближайший звонок — его и называет строка', () {
    final at = DateTime(2026, 11, 2, 12);
    expect(nextRing(at, [60, 0], now), DateTime(2026, 11, 2, 11));
    expect(nextRing(at, [60, 0], DateTime(2026, 11, 2, 11, 30)), at);
    expect(nextRing(at, [60, 0], DateTime(2026, 11, 2, 13)), at);
  });
}
