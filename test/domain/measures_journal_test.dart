import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/domain/chart.dart';
import 'package:stowa/domain/chart_cue.dart';
import 'package:stowa/domain/measures.dart';
import 'package:stowa/domain/question_cue.dart';
import 'package:stowa/domain/tally.dart';

// Дневник чего угодно (22.12.2026): силовые, лекарства, пробег и топливо, счётчики
void main() {
  final written = DateTime(2026, 12, 22, 9, 30);
  List<Measure> read(String text, {DateTime? at}) => measuresOf(itemId: 'n', title: '', body: text, written: at ?? written);
  String n(double value) => value == value.roundToDouble() ? '${value.round()}' : '$value';
  List<String> short(String text) => [for (final one in read(text)) [one.key.startsWith('x:') ? one.label : one.key, n(one.value), ?one.unit].join(' ')];

  group('силовые', () {
    test('рабочий вес — как ни запиши; день тренировки — сам', () {
      for (final text in [
        'жим лёжа 60 на 8, 3 раза', 'жим лёжа 60х8х3', 'Жим лёжа 60x8x3', 'жим лёжа 60*8*3', 'жим лёжа 60 кг 3х8', 'жим лёжа 3х8 60 кг', 'жим лёжа 3х8 по 60 кг', 'Жим лёжа: 60 кг на 8, 3 подхода', 'жим лёжа 60 кг', //
        'жим лёжа 50х10, 55х8, 60х6',
      ]) {
        expect(short(text).map((one) => one.toLowerCase()), ['жим лёжа 60 kg', 'workout 1 x'], reason: text);
      }
      expect(short('присед 100х5х5'), ['присед 100 kg', 'workout 1 x']);
      expect(short('становая тяга 120 кг 5х3'), ['становая тяга 120 kg', 'workout 1 x']);
    });

    test('со своим весом — сколько раз всего', () {
      expect(short('подтягивания 3х10'), ['подтягивания 30 x', 'workout 1 x']);
      expect(short('подтягивания 12, 10, 8'), ['подтягивания 30 x', 'workout 1 x']);
      expect(short('отжимания 40 раз'), ['отжимания 40 x', 'workout 1 x']);
      expect(short('отжимания 40'), ['отжимания 40 x', 'workout 1 x']);
    });

    test('несколько упражнений за день — одна тренировка; своя запись о ней главнее', () {
      expect(short('жим лёжа 60х8х3\nприсед 100х5х5\nподтягивания 3х10').where((one) => one.startsWith('workout')), ['workout 1 x']);
      expect(short('тренировка 70 минут\nжим лёжа 60х8х3').where((one) => one.startsWith('workout')), ['workout 70 min']);
    });

    test('семь языков', () {
      for (final (text, label) in const [
        ('bench press 60x8x3', 'bench press'), ('squat 100 kg 5x5', 'squat'), ('жим лежачи 60х8х3', 'жим лежачи'), ('присідання 100х5х5', 'присідання'), ('împins la piept 60x8x3', 'împins la piept'), ('genuflexiuni 100x5x5', 'genuflexiuni'), //
        ('wyciskanie 60x8x3', 'wyciskanie'), ('przysiad 100x5x5', 'przysiad'), ('Bankdrücken 60x8x3', 'Bankdrücken'), ('Kniebeugen 100x5x5', 'Kniebeugen'), ('press de banca 60x8x3', 'press de banca'), ('sentadilla 100x5x5', 'sentadilla'),
      ]) {
        final got = read(text);
        expect((got.first.label, got.first.unit), (label, 'kg'), reason: text);
      }
    });

    test('не силовая', () {
      for (final text in ['доска 50х100х3', 'доска 50х100', 'плитка 30х30 см', 'коробка 10 кг 3х4', '- [ ] жим 60х8х3', 'жим лёжа завтра', 'купить жим за 3000', 'экран 1920х1080']) {
        expect(read(text).where((one) => one.unit == 'kg' || one.key == 'workout'), isEmpty, reason: text);
      }
    });
  });

  group('лекарства и витамины', () {
    test('доза с единицей, время и глагол не мешают', () {
      expect(short('ибупрофен 400 мг'), ['ибупрофен 400 mg']);
      expect(short('выпил ибупрофен 400 мг в 14:30'), ['ибупрофен 400 mg']);
      expect(short('витамин D 2000 МЕ'), ['витамин D 2000 iu']);
      expect(short('Витамин B12 500 мкг утром'), ['Витамин B12 500 mcg']);
      expect(short('инсулин 6 ед'), ['инсулин 6 u']);
      expect(short('нурофен 2 таблетки'), ['нурофен 2 tab']);
      expect(short('took ibuprofen 400 mg at 14:30'), ['ibuprofen 400 mg']);
      expect(short('Magnesium 300 mg abends'), ['Magnesium 300 mg']);
      expect(short('am luat ibuprofen 400 mg'), ['ibuprofen 400 mg']);
      expect(short('wziąłem ibuprofen 400 mg'), ['ibuprofen 400 mg']);
      expect(short('tomé ibuprofeno 400 mg'), ['ibuprofeno 400 mg']);
    });

    test('доза за день складывается, за месяц — в среднем за день', () {
      final all = [...read('ибупрофен 400 мг\nибупрофен 200 мг'), ...read('ибупрофен 200 мг', at: DateTime(2026, 12, 20))];
      final spec = ChartSpec(kind: ChartKind.line, of: ownKey('ибупрофен'));
      expect([for (final one in pointsOf(spec, all).points) one.value], [200, 600]);
      expect(barsOf(spec, all, now: written).bars.last.value, 400);
    });

    test('назначение, анализ и состав — не приём', () {
      for (final text in ['ибупрофен 400 мг 3 раза в день', 'принимать магний 300 мг', 'врач прописал ибупрофен 400 мг', 'пить по 400 мг ибупрофена', 'ибупрофен 400 мг, 5 дней', 'холестерин 200 мг/дл', '- [ ] ибупрофен 400 мг', 'купить ибупрофен 400 мг']) {
        expect(read(text).where((one) => one.unit == 'mg'), isEmpty, reason: text);
      }
    });
  });

  group('машина', () {
    test('пробег и литры, деньги остаются тратой', () {
      expect(short('пробег 120500'), ['mileage 120500 km']);
      expect(short('Пробег: 120 500 км'), ['mileage 120500 km']);
      expect(short('заправил 40 л на 900 лей, пробег 120500'), ['fuel 40 l', 'money 900 MDL', 'mileage 120500 km']);
      expect(read('заправка 40 л 900 лей').last.group, 'transport');
      expect(short('бензин 900 лей'), ['money 900 MDL']);
      expect(short('бензин 95 40 л 900 лей'), ['fuel 40 l', 'money 900 MDL']);
      expect(short('odometer 120500, fuel 40 l'), ['fuel 40 l', 'mileage 120500 km']);
      expect(short('вода 2 л'), ['water 2 l']);
      expect(short('пробежка 10 км'), ['workout 10 km']);
      // по-украински «пробіг» — и показание, и пробежка: различает число
      expect(short('пробіг 5 км'), ['workout 5 km']);
      expect(short('пробігла 5 км'), ['workout 5 km']);
      expect(short('пробіг 120500 км'), ['mileage 120500 km']);
      // фраза целиком — модели, а не свой показатель «там»
      for (final (phrase, kind) in [('глянул на одометр, там уже 121300 км, время летит', 'mileage'), ('на заправке залил почти полный бак, вышло 43 литра', 'fuel')]) {
        final note = measuresIn(itemId: 'n', title: '', body: phrase, written: DateTime(2026, 12, 22));
        expect(note.found, isEmpty, reason: phrase);
        expect(note.open.single.kinds, contains(kind), reason: phrase);
      }
      // испанское «peso» — вес человека, «peso muerto» — становая
      expect(short('peso 84 kg'), ['weight 84 kg']);
      expect(short('peso 84 x 3'), isNot(contains('peso 84 kg')));
      expect(short('peso muerto 90x5x3'), ['peso muerto 90 kg', 'workout 1 x']);
      expect(read('масло 4 л').where((one) => one.key == 'fuel'), isEmpty);
    });

    test('расход считается между заправками с пробегом', () {
      final all = withConsumption([
        ...read('заправил 40 л, пробег 120000', at: DateTime(2026, 12, 1)),
        ...read('заправил 35 л, пробег 120500', at: DateTime(2026, 12, 8)),
        ...read('заправил 20 л', at: DateTime(2026, 12, 10)),
        ...read('заправил 30 л, пробег 121250', at: DateTime(2026, 12, 20)),
      ]);
      // заправка без пробега не теряется: её литры — в следующем отрезке
      expect([for (final one in all) if (one.key == 'consumption') (one.at.day, double.parse(one.value.toStringAsFixed(2)), one.unit)], [(8, 7.0, 'l/100km'), (20, 6.67, 'l/100km')]);
    });

    test('ошибка в пробеге расхода не даёт', () {
      final all = withConsumption([...read('заправил 40 л, пробег 120000', at: DateTime(2026, 12, 1)), ...read('заправил 35 л, пробег 12050', at: DateTime(2026, 12, 8)), ...read('заправил 35 л, пробег 120005', at: DateTime(2026, 12, 9))]);
      expect(all.where((one) => one.key == 'consumption'), isEmpty);
    });

    test('счётчик и пробег столбцами — сколько за месяц, а не показание', () {
      final all = [
        ...read('Счётчик воды: 100 м³', at: DateTime(2026, 10, 30)), ...read('Счётчик воды: 107 м³', at: DateTime(2026, 11, 29)), ...read('Счётчик воды: 112,5 м³', at: DateTime(2026, 12, 20)), //
      ];
      final bars = barsOf(ChartSpec(kind: ChartKind.bars, of: ownKey('Счётчик воды')), all, now: written).bars;
      expect([for (final one in bars.skip(5)) one.value], [0, 7, 5.5]);
    });
  });

  group('спросить и построить', () {
    final all = [...read('жим лёжа 60х8х3\nжим стоя 40х8х3'), ...read('жим лёжа 65х5х3', at: DateTime(2026, 12, 15)), ...read('присед 100х5х5')];
    final own = {for (final one in all) if (one.key.startsWith('x:')) one.key};

    test('название из двух слов', () {
      final asked = questionCue('максимальный жим лёжа', now: written, ownKeys: own)!;
      expect((asked.how, tallyOf(asked, all, now: written)!.values.single), (TallyHow.max, (65.0, 'kg')));
      expect(chartCue('график жима лёжа', ownKeys: own)?.of, ownKey('жим лёжа'));
      expect(chartCue('график приседа', ownKeys: own)?.of, ownKey('присед'));
      // «жим» — их два: какой, не угадываем
      expect(questionCue('максимальный жим', now: written, ownKeys: own), isNull);
    });

    test('расход топлива — не траты', () {
      expect(chartCue('график расхода топлива')?.of, 'consumption');
      expect(questionCue('какой средний расход бензина', now: written)?.of, 'consumption');
      expect(chartCue('fuel consumption chart')?.of, 'consumption');
      expect(chartCue('график расходов')?.of, 'money');
    });
  });

  // отпечатки строк — ключ к прочитанному моделью
  test('строки для модели не изменились', () {
    const lines = ['взял в аптеке ибупрофен за 80 и бинт за 30', 'заправились с Федей пополам, вышло 450'];
    final note = measuresIn(itemId: 'n', title: '', body: lines.join('\n'), written: written);
    expect([for (final one in note.open) one.stamp], [for (final line in lines) lineStamp(line)]);
  });
}
