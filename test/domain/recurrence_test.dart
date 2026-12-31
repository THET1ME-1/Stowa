import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/recurrence.dart';

Recurrence rule(String text) => Recurrence.parse(text)!;

void main() {
  // среда, 30 декабря 2026
  final wednesday = DateTime(2026, 12, 30, 9);

  test('правило пишется и читается тем же', () {
    for (final text in [
      'FREQ=DAILY;BYHOUR=9;BYMINUTE=0',
      'FREQ=HOURLY;INTERVAL=8;BYHOUR=9;BYMINUTE=0',
      'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,TH;BYHOUR=19;BYMINUTE=30',
      'FREQ=MONTHLY;BYMONTHDAY=5,20;BYHOUR=9;BYMINUTE=0',
      'FREQ=YEARLY;BYMONTH=5;BYMONTHDAY=9;BYHOUR=9;BYMINUTE=0',
    ]) {
      expect(rule(text).toString(), text);
    }
  });

  test('чужое и испорченное правило не читается', () {
    for (final text in ['', 'каждый день', 'FREQ=DAILY', 'FREQ=DAILY;COUNT=3;BYHOUR=9;BYMINUTE=0', 'FREQ=DAILY;INTERVAL=0;BYHOUR=9;BYMINUTE=0', 'FREQ=WEEKLY;BYDAY=XX;BYHOUR=9;BYMINUTE=0', 'FREQ=DAILY;BYHOUR=25;BYMINUTE=0', 'FREQ=MONTHLY;BYMONTHDAY=40;BYHOUR=9;BYMINUTE=0', 'FREQ=MONTHLY;BYHOUR=9;BYMINUTE=0']) {
      expect(Recurrence.parse(text), isNull, reason: text);
    }
  });

  test('следующий раз: дни, недели, месяцы, годы', () {
    DateTime next(String text, DateTime anchor, [DateTime? after]) => rule(text).next(anchor, after ?? anchor);
    expect(next('FREQ=DAILY;BYHOUR=9;BYMINUTE=0', wednesday), DateTime(2026, 12, 31, 9));
    expect(next('FREQ=DAILY;INTERVAL=3;BYHOUR=9;BYMINUTE=0', wednesday, DateTime(2027, 1, 3)), DateTime(2027, 1, 5, 9));
    expect(next('FREQ=WEEKLY;BYDAY=MO,TH;BYHOUR=9;BYMINUTE=0', wednesday), DateTime(2026, 12, 31, 9));
    // через неделю считается от недели прошлого раза
    expect(next('FREQ=WEEKLY;INTERVAL=2;BYDAY=WE;BYHOUR=9;BYMINUTE=0', wednesday), DateTime(2027, 1, 13, 9));
    expect(next('FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,FR;BYHOUR=9;BYMINUTE=0', DateTime(2026, 12, 28, 9)), DateTime(2027, 1, 1, 9));
    expect(next('FREQ=HOURLY;INTERVAL=8;BYHOUR=9;BYMINUTE=0', wednesday, DateTime(2026, 12, 31, 1)), DateTime(2026, 12, 31, 9));
    expect(next('FREQ=YEARLY;BYMONTH=12;BYMONTHDAY=30;BYHOUR=9;BYMINUTE=0', wednesday), DateTime(2027, 12, 30, 9));
  });

  test('31-е в коротком месяце — его последний день, а потом снова 31-е', () {
    final monthly = rule('FREQ=MONTHLY;BYMONTHDAY=31;BYHOUR=9;BYMINUTE=0');
    final february = monthly.next(DateTime(2027, 1, 31, 9), DateTime(2027, 1, 31, 9));
    expect(february, DateTime(2027, 2, 28, 9));
    expect(monthly.next(february, february), DateTime(2027, 3, 31, 9));
    final leap = rule('FREQ=YEARLY;BYMONTH=2;BYMONTHDAY=29;BYHOUR=9;BYMINUTE=0');
    expect(leap.next(DateTime(2024, 2, 29, 9), DateTime(2024, 3, 1)), DateTime(2025, 2, 28, 9));
  });

  test('перенесённый раз серию не сдвигает', () {
    // понедельничное перенесли на вторник 15:00 — дальше снова понедельник в 9
    expect(rule('FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0').next(DateTime(2026, 12, 29, 15), DateTime(2026, 12, 29, 15)), DateTime(2027, 1, 4, 9));
  });

  test('первый раз — не раньше названного момента', () {
    expect(rule('FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0').first(wednesday), DateTime(2027, 1, 4, 9));
    expect(rule('FREQ=WEEKLY;BYDAY=WE;BYHOUR=9;BYMINUTE=0').first(wednesday), wednesday);
    expect(rule('FREQ=MONTHLY;BYMONTHDAY=5,20;BYHOUR=9;BYMINUTE=0').first(wednesday), DateTime(2027, 1, 5, 9));
    expect(rule('FREQ=DAILY;BYHOUR=8;BYMINUTE=0').first(wednesday), DateTime(2026, 12, 31, 8));
  });

  test('ход серии: пропущенный и ближайший', () {
    final daily = rule('FREQ=DAILY;BYHOUR=9;BYMINUTE=0');
    // не закрывали три дня: пропущен один, последний
    final turns = daily.turns(DateTime(2026, 12, 27, 9), DateTime(2026, 12, 30, 12));
    expect((turns.missed, turns.next), (wednesday, DateTime(2026, 12, 31, 9)));
    final ahead = daily.turns(wednesday, DateTime(2026, 12, 30, 8));
    expect((ahead.missed, ahead.next), (null, wednesday));
  });

  test('новый день и час меняют саму серию', () {
    final friday = DateTime(2027, 1, 1, 18, 30);
    expect(rule('FREQ=WEEKLY;BYDAY=MO;BYHOUR=9;BYMINUTE=0').movedTo(friday).toString(), 'FREQ=WEEKLY;BYDAY=FR;BYHOUR=18;BYMINUTE=30');
    // дней несколько — день в серии уже есть или добавлять его не просили: меняется час
    expect(rule('FREQ=WEEKLY;BYDAY=MO,FR;BYHOUR=9;BYMINUTE=0').movedTo(friday).toString(), 'FREQ=WEEKLY;BYDAY=MO,FR;BYHOUR=18;BYMINUTE=30');
    expect(rule('FREQ=MONTHLY;BYMONTHDAY=5;BYHOUR=9;BYMINUTE=0').movedTo(friday).toString(), 'FREQ=MONTHLY;BYMONTHDAY=1;BYHOUR=18;BYMINUTE=30');
  });
}
