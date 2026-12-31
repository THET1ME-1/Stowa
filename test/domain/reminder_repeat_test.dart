import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/recurrence.dart';
import 'package:stowa/domain/reminder_parser.dart';

// понедельник, 2 ноября 2026, 10:00
final now = DateTime(2026, 11, 2, 10);

String? repeat(String text) => parseReminder(text, now)?.repeat?.toString();

void expectRules(Map<String, (String, DateTime)> cases) {
  for (final MapEntry(key: text, value: (rule, at)) in cases.entries) {
    final found = parseReminder(text, now);
    expect((found?.repeat?.toString(), found?.at), (rule, at), reason: text);
  }
}

const nine = 'BYHOUR=9;BYMINUTE=0';

void main() {
  test('русский', () {
    expectRules({
      'каждый понедельник вынести мусор': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'каждую среду и пятницу в 19 бассейн': ('FREQ=WEEKLY;BYDAY=WE,FR;BYHOUR=19;BYMINUTE=0', DateTime(2026, 11, 4, 19)),
      'бассейн по вторникам и четвергам в 19:30': ('FREQ=WEEKLY;BYDAY=TU,TH;BYHOUR=19;BYMINUTE=30', DateTime(2026, 11, 3, 19, 30)),
      'по пн, ср и пт в 7 утра зарядка': ('FREQ=WEEKLY;BYDAY=MO,WE,FR;BYHOUR=7;BYMINUTE=0', DateTime(2026, 11, 4, 7)),
      'по будням в 8 зарядка': ('FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=0', DateTime(2026, 11, 3, 8)),
      'по выходным в 11 звонить бабушке': ('FREQ=WEEKLY;BYDAY=SA,SU;BYHOUR=11;BYMINUTE=0', DateTime(2026, 11, 7, 11)),
      '5 числа каждого месяца оплатить интернет': ('FREQ=MONTHLY;BYMONTHDAY=5;$nine', DateTime(2026, 11, 5, 9)),
      'каждое 5 и 20 число сдать показания': ('FREQ=MONTHLY;BYMONTHDAY=5,20;$nine', DateTime(2026, 11, 5, 9)),
      'в последний день каждого месяца отчёт': ('FREQ=MONTHLY;BYMONTHDAY=31;$nine', DateTime(2026, 11, 30, 9)),
      'каждый день в 22:00 таблетка': ('FREQ=DAILY;BYHOUR=22;BYMINUTE=0', DateTime(2026, 11, 2, 22)),
      'каждый день пить воду': ('FREQ=DAILY;$nine', DateTime(2026, 11, 3, 9)),
      'напоминай каждый день про воду': ('FREQ=DAILY;$nine', DateTime(2026, 11, 3, 9)),
      'каждое утро делать зарядку': ('FREQ=DAILY;$nine', DateTime(2026, 11, 3, 9)),
      'каждый вечер в 9 принять таблетку': ('FREQ=DAILY;BYHOUR=21;BYMINUTE=0', DateTime(2026, 11, 2, 21)),
      'каждые 2 недели в пятницу менять бельё': ('FREQ=WEEKLY;INTERVAL=2;BYDAY=FR;$nine', DateTime(2026, 11, 6, 9)),
      'раз в три дня поливать цветы': ('FREQ=DAILY;INTERVAL=3;$nine', DateTime(2026, 11, 3, 9)),
      'раз в полгода проверить зубы': ('FREQ=MONTHLY;INTERVAL=6;BYMONTHDAY=3;$nine', DateTime(2026, 11, 3, 9)),
      'каждые 8 часов пить антибиотик': ('FREQ=HOURLY;INTERVAL=8;BYHOUR=18;BYMINUTE=0', DateTime(2026, 11, 2, 18)),
      'каждый год 9 мая поздравить деда': ('FREQ=YEARLY;BYMONTH=5;BYMONTHDAY=9;$nine', DateTime(2027, 5, 9, 9)),
    });
  });

  test('украинский', () {
    expectRules({
      'кожного понеділка винести сміття': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'щосереди о 19 басейн': ('FREQ=WEEKLY;BYDAY=WE;BYHOUR=19;BYMINUTE=0', DateTime(2026, 11, 4, 19)),
      'щодня о 22:00 таблетка': ('FREQ=DAILY;BYHOUR=22;BYMINUTE=0', DateTime(2026, 11, 2, 22)),
      '5 числа кожного місяця оплатити інтернет': ('FREQ=MONTHLY;BYMONTHDAY=5;$nine', DateTime(2026, 11, 5, 9)),
      'раз на 2 тижні полити кактус': ('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU;$nine', DateTime(2026, 11, 3, 9)),
      'у будні о 8 зарядка': ('FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=0', DateTime(2026, 11, 3, 8)),
    });
  });

  test('английский', () {
    expectRules({
      'every Monday take out the trash': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'gym every Tuesday and Thursday at 7 pm': ('FREQ=WEEKLY;BYDAY=TU,TH;BYHOUR=19;BYMINUTE=0', DateTime(2026, 11, 3, 19)),
      'on weekdays at 8 workout': ('FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR;BYHOUR=8;BYMINUTE=0', DateTime(2026, 11, 3, 8)),
      'pay rent on the 1st of every month': ('FREQ=MONTHLY;BYMONTHDAY=1;$nine', DateTime(2026, 12, 1, 9)),
      'water plants every day': ('FREQ=DAILY;$nine', DateTime(2026, 11, 3, 9)),
      'every other day water plants': ('FREQ=DAILY;INTERVAL=2;$nine', DateTime(2026, 11, 3, 9)),
      'every 2 weeks at 10 am change sheets': ('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU;BYHOUR=10;BYMINUTE=0', DateTime(2026, 11, 3, 10)),
      'every year on May 9 call grandpa': ('FREQ=YEARLY;BYMONTH=5;BYMONTHDAY=9;$nine', DateTime(2027, 5, 9, 9)),
    });
  });

  test('немецкий, испанский, польский, румынский', () {
    expectRules({
      'jeden Montag Müll rausbringen': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'dienstags um 19 Uhr Schwimmen': ('FREQ=WEEKLY;BYDAY=TU;BYHOUR=19;BYMINUTE=0', DateTime(2026, 11, 3, 19)),
      'am 5. jedes Monats Miete zahlen': ('FREQ=MONTHLY;BYMONTHDAY=5;$nine', DateTime(2026, 11, 5, 9)),
      'alle 2 Wochen um 10 Uhr putzen': ('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU;BYHOUR=10;BYMINUTE=0', DateTime(2026, 11, 3, 10)),
      'cada lunes sacar la basura': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'el 5 de cada mes pagar internet': ('FREQ=MONTHLY;BYMONTHDAY=5;$nine', DateTime(2026, 11, 5, 9)),
      'todos los días a las 22 pastilla': ('FREQ=DAILY;BYHOUR=22;BYMINUTE=0', DateTime(2026, 11, 2, 22)),
      'w każdy poniedziałek wynieść śmieci': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'codziennie o 22 tabletka': ('FREQ=DAILY;BYHOUR=22;BYMINUTE=0', DateTime(2026, 11, 2, 22)),
      'co 2 tygodnie zmienić pościel': ('FREQ=WEEKLY;INTERVAL=2;BYDAY=TU;$nine', DateTime(2026, 11, 3, 9)),
      'în fiecare luni duc gunoiul': ('FREQ=WEEKLY;BYDAY=MO;$nine', DateTime(2026, 11, 9, 9)),
      'zilnic la 22 pastila': ('FREQ=DAILY;BYHOUR=22;BYMINUTE=0', DateTime(2026, 11, 2, 22)),
    });
  });

  test('не повтор', () {
    for (final text in [
      'каждый день одно и то же',
      'он каждый день опаздывает на работу и никому не говорит',
      'I run every day',
      'every day is the same',
      'магазин по понедельникам закрыт',
      'closed on Mondays',
      'каждый раз забываю зонт',
      'завтра в 10 стрижка',
      'таблетка 2 раза в день',
      'каждый из нас',
      'через день',
      'weekly report',
      'daily standup notes',
      'monthly budget review',
      'Lunar New Year party',
      'каждый день пять минут тишины',
      'каждый день почти одинаковый',
      'co to jest',
    ]) {
      expect(repeat(text), isNull, reason: text);
    }
  });

  test('текст, который человек не видел с чипом, повторяется только по просьбе', () {
    expect(parseReminder('каждый понедельник у нас планёрка в 10', now, unseen: true)?.repeat, isNull);
    expect(parseReminder('напоминай каждый понедельник про планёрку', now, unseen: true)?.repeat, isNotNull);
  });

  test('повтор, выбранный вместо написанного, начинается с ближайшего дня', () {
    // вторник: до понедельника из текста ещё неделя, а четверг послезавтра
    final tuesday = DateTime(2026, 11, 3, 10);
    final rule = Recurrence.parse('FREQ=WEEKLY;BYDAY=MO,TH;BYHOUR=9;BYMINUTE=0')!;
    expect(parseReminder('каждый понедельник вынести мусор', tuesday)!.firstOf(rule, tuesday), DateTime(2026, 11, 5, 9));
    // назван свой день — серия начинается с него
    expect(parseReminder('10 ноября в 9 вынести мусор', tuesday)!.firstOf(rule, tuesday), DateTime(2026, 11, 12, 9));
  });

  test('одноразовое рядом осталось прежним', () {
    expect(parseReminder('в понедельник в 12 стрижка', now)?.at, DateTime(2026, 11, 2, 12));
    expect(parseReminder('каждый день одно и то же', now), isNull);
  });

  test('повтор уходит из заголовка вместе с часом', () {
    String rest(String text) => parseReminder(text, now)!.restOf(text);
    expect(rest('каждый понедельник вынести мусор'), 'вынести мусор');
    expect(rest('бассейн по вторникам и четвергам в 19:30'), 'бассейн');
    expect(rest('напоминай каждый день в 10 пить воду'), 'пить воду');
    expect(rest('5 числа каждого месяца оплатить интернет'), 'оплатить интернет');
  });

  test('событие с повтором напоминает заранее, как и разовое', () {
    expect(parseReminder('каждый вторник в 19 бассейн', now)!.leads([60, 0]), [60, 0]);
    expect(parseReminder('каждый понедельник вынести мусор', now)!.leads([60, 0]), [0]);
    expect(parseReminder('каждый вторник в 19 бассейн, напомни за 2 часа', now)!.leads([60, 0]), [120]);
  });
}
