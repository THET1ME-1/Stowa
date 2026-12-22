/// Числа в обычном тексте: «вес 84,1», «такси 120», «бег 40», «спал 7 часов», «настроение: 7».
/// Из них строятся графики. Без ИИ, на семи языках интерфейса.
///
/// Берётся короткая ясная запись «что — сколько», а не всякое число: в прозе цифры бывают
/// о чём угодно, и лишняя точка на графике хуже пропущенной.
library;

import 'measures_reading.dart';
import 'money.dart';
import 'note_blocks.dart' show tableCells, tableDivider;
import 'search_query.dart' show isServiceWord, periodIn;
import 'topics.dart';
import 'word_forms.dart';

export 'measures_reading.dart';

part 'measures_journal.dart';

/// Одна запись: что, сколько, когда и из какой заметки.
class Measure {
  const Measure({required this.itemId, required this.key, required this.value, required this.at, this.unit, this.group, this.label = '', this.goal = false});

  final String itemId;

  /// Что измерено: `weight`, `sleep`, `steps`, `water`, `pulse`, `pressure` (верхнее),
  /// `pressure_low`, `workout`, `money`, `income`
  /// или своё — `x:основа слова`.
  final String key;
  final double value;
  final DateTime at;

  /// `kg`, `lb`, `h`, `min`, `km`, `l`, `p`, `%`… или код валюты. Не названа — null.
  final String? unit;

  /// Часть целого: группа трат (`food`) или вид тренировки (`run`).
  final String? group;

  /// Слово человека, как написано: «Настроение», «такси».
  final String label;

  /// Это цель, а не запись. Пустой [key] — «цель 78» без названия.
  final bool goal;

  Measure asGoal() => Measure(itemId: itemId, key: key, value: value, at: at, unit: unit, group: group, label: label, goal: true);

  Measure regrouped(String group, {String? label, DateTime? at}) =>
      Measure(itemId: itemId, key: key, value: value, at: at ?? this.at, unit: unit, group: group, label: label ?? this.label, goal: goal);
}

/// Группы трат по порядку показа; незнакомое — `other`.
const moneyGroups = ['food', 'cafe', 'home', 'transport', 'health', 'clothes', 'fun', 'other'];

Set<String> _set(String words) => {for (final word in words.split(' ')) if (word.isNotEmpty) foldText(word)};

// слова показателей: сверяются целиком и по основе
final _metrics = <String, Set<String>>{
  'weight': _set('вес веса весу вешу весил весить вага ваги важу weight weigh weighed greutate greutatea waga ważę gewicht wiege peso pesé'),
  'sleep': _set('сон сна спал спала поспал поспала сну спав sleep slept somn somnul dormit sen snu spałem spałam schlaf geschlafen sueño dormí dormido'),
  'steps': _set('шаги шагов шага кроки кроків steps step pași pasi kroki kroków schritte pasos'),
  'water': _set('вода воды воду води water apă apa woda wody wasser agua'),
  'pulse': _set('пульс pulse puls tętno pulso'),
  // пара «120/80» читается отдельно ([_pressure]); здесь — слово для «график давления» и цели
  'pressure': _set('давление давления тиск тиску pressure tensiune tensiunea ciśnienie ciśnienia blutdruck presión'),
  'mileage': _set('пробег пробега одометр одометра одометр пробіг пробігу odometer mileage kilometraj kilometrajul przebieg przebiegu kilometerstand kilometraje'),
  'calories': _set('калории калорий калория калорії калорій ккал calories calorie kcal calorii kalorie kalorii kalorien calorías'),
  'protein': _set('белки белков белок білки білків білок protein proteins proteine białko białka eiweiß proteínas proteina'),
  'fat': _set('жиры жиров жири жирів fat fats grăsimi tłuszcze tłuszcz fett fette grasas'),
  'carbs': _set('углеводы углеводов вуглеводи вуглеводів carbs carbohydrates carbohidrați glucide węglowodany kohlenhydrate carbohidratos hidratos'),
};

/// Съеденное: пишется по приёмам пищи, а смотрят на день целиком.
const nutrients = {'calories', 'protein', 'fat', 'carbs'};

/// Показатель, который раньше был «своим» по слову: графики, заведённые до 22.12.2026 как
/// `x:калор`, показывают те же калории.
String currentKey(String key) {
  if (!key.startsWith('x:')) return key;
  final metric = metricOf(key.substring(2).split(' ').first);
  return metric != null && nutrients.contains(metric) ? metric : key;
}

// «завтрак 450 ккал», «съел 450 ккал»: калории съеденные. «Сжёг 450 ккал» и «Сникерс 500 ккал» — нет
final _meals = _set(
  'завтрак обед ужин перекус полдник съел съела поел поела съедено сніданок обід вечеря перекус з’їв з’їла з’їдено breakfast lunch dinner supper snack ate eaten '
  'micul dejun prânz cină gustare mâncat śniadanie obiad kolacja przekąska zjadłem zjadłam zjedzone frühstück mittagessen abendessen snack gegessen desayuno almuerzo cena merienda comido comí',
);
// итог дня главнее строк той же заметки, из которых он сложен
final _totalWords = _set('итого итог всего загалом разом усього total sum razem suma łącznie gesamt insgesamt');
// взвешивание: число рядом — вес, и называть его не надо
final _weighIn = _set('взвесился взвесилась взвешивание весы весах зважився зважилась ваги scale scales weighed cântărit cântar ważyłem ważyłam waga gewogen waage pesado báscula balanza');
final _weighLight = _set('показали показал показывают показали show shows showed arată pokazała zeigt marca');
// «похудел до 80»: вес, только когда названо, до скольких, а не на сколько
final _slimmed = _set('похудел похудела поправился поправилась схуд схудла погладшав slăbit schudłem schudłam abgenommen zugenommen adelgacé');
final _slimmedKg = _set('сбросил сбросила скинул скинула набрал набрала скинув скинула набрав lost dropped');
final _until = _set('до do bis auf până to hasta a');
final _workouts = <String, Set<String>>{
  'run': _set('бег бегал бегала пробежка пробежек пробежал пробежала пробежку біг бігав бігала пробіг пробігла пробіжка run ran running alergat alergare bieg biegałem biegałam bieganie laufen gelaufen joggen correr corrí carrera'),
  'gym': _set('тренировка тренировку тренировки тренировок тренувань тренировался тренировалась зал тренажёрка силовая тренування workout gym training antrenament sală trening siłownia fitness krafttraining entrenamiento gimnasio entreno'),
  'yoga': _set('йога йогу yoga joga растяжка stretching'),
  'swim': _set('плавание плавал плавала бассейн плавання swim swimming swam înot pływanie basen schwimmen natación'),
  'bike': _set('велосипед велик велотренажёр bike cycling bicicletă rower radfahren bicicleta'),
  'walk': _set('прогулка прогулку прогулок гулял гуляла ходьба прогулянка прогулянки walk walks walked walking plimbare plimbări spacer spacery spaziergang spaziergänge paseo paseos caminata'),
};
// траты, понятные без валюты: «такси 120». «Молоко 2» сюда нельзя: это количество
final _spending = <String, Set<String>>{
  'food': _set('продукты продуктов супермаркет рынок groceries alimente cumpărături zakupy lebensmittel einkauf supermercado'),
  'cafe': _set('кофе кафе обед обеды ужин завтрак пицца ресторан бар доставка кава обід вечеря піца coffee cafe lunch dinner breakfast pizza restaurant cafea prânz cină kawa obiad kolacja kaffee mittagessen abendessen café almuerzo cena'),
  'home': _set('аренда квартплата коммуналка электричество интернет отопление оренда комуналка інтернет rent electricity internet chirie curent czynsz prąd miete strom alquiler luz'),
  'transport': _set('такси бензин заправка автобус метро троллейбус маршрутка парковка проезд поезд таксі паркування taxi uber gas fuel bus metro parking train benzină autobuz tren paliwo pociąg benzin bahn gasolina autobús'),
  'health': _set('аптека лекарства врач анализы стоматолог ліки лікар pharmacy medicine doctor dentist farmacie medicamente apteka leki lekarz apotheke arzt farmacia médico'),
  'clothes': _set('одежда обувь одяг взуття clothes shoes haine pantofi ubrania buty kleidung schuhe ropa zapatos'),
  'fun': _set('кино игры игра подписка концерт кіно підписка cinema movie game subscription concert abonament film kino abo cine suscripción'),
};
// с валютой узнаётся больше слов: это уже точно деньги
final _spendingMore = <String, Set<String>>{
  // здесь же названия самих групп: «Еда: 240 лей» пишут и руками, и с чека
  'food': _set('хлеб молоко мясо сыр овощи фрукты хліб м’ясо bread milk meat cheese еда еду їжа їжу food mâncare jedzenie essen comida'),
  'cafe': _set('cafés cafenea cafenele kawiarnia kawiarnie'),
  'home': _set('свет газ мебель ремонт лампа світло меблі дом дім home casă dom wohnen hogar'),
  'transport': _set('транспорт transport transporte verkehr заправил заправила заправился заправилась заправив'),
  'health': _set('здоровье здоров’я health sănătate zdrowie gesundheit salud'),
  'clothes': _set('кроссовки куртка джинсы штаны футболка кросівки sneakers jacket jeans'),
  'fun': _set('билет билеты книга книги квиток tickets ticket book отдых дозвілля fun distracție rozrywka freizeit ocio'),
};
final _income = _set('продал продала продажа продажи зарплата зп аванс доход гонорар премия получил получила продав зарплатня sold sale salary income wage paycheck vândut salariu venit sprzedałem wypłata pensja przychód verkauft gehalt lohn einnahme vendí venta sueldo ingreso');
final _bought = _set('купил купила потратил потратила заплатил заплатила отдал отдала оплатил оплатила за на купив витратив bought spent paid for cumpărat plătit cheltuit kupiłem kupiłam wydałem zapłaciłem gekauft bezahlt ausgegeben für compré pagué gasté por');
final _goalWords = _set('цель цели ціль мета goal target obiectiv țintă cel ziel meta objetivo норма нормы норму norm norma normă');
final _wantWords = _set('хочу хотим хочется want хотів vreau chcę will quiero');
// рядом с показателем можно: они не меняют, о чём запись
final _light = _set('сегодня вчера утром вечером днём ночью сейчас мой моя моё мои уже всего итого за около почти примерно было стал стало today morning evening now my about azi dimineața dziś rano heute morgens hoy mañana выпил выпила прошёл прошла сделал сделала drank did натощак после до часов съел съела съедено вышло получилось');

const _units = <String, (String unit, double factor)>{
  'кг': ('kg', 1), 'kg': ('kg', 1), 'кило': ('kg', 1), 'kilo': ('kg', 1), 'lb': ('lb', 1), 'lbs': ('lb', 1), 'фунтов': ('lb', 1), //
  'ч': ('h', 1), 'час': ('h', 1), 'часа': ('h', 1), 'часов': ('h', 1), 'год': ('h', 1), 'годин': ('h', 1), 'години': ('h', 1), 'h': ('h', 1), 'hr': ('h', 1), 'hrs': ('h', 1), 'hour': ('h', 1), 'hours': ('h', 1),
  'ore': ('h', 1), 'godz': ('h', 1), 'godzin': ('h', 1), 'godziny': ('h', 1), 'std': ('h', 1), 'stunden': ('h', 1), 'horas': ('h', 1), 'hora': ('h', 1), //
  'мин': ('min', 1), 'минут': ('min', 1), 'минуты': ('min', 1), 'минута': ('min', 1), 'хв': ('min', 1), 'хвилин': ('min', 1), 'min': ('min', 1), 'mins': ('min', 1), 'minutes': ('min', 1), 'minute': ('min', 1), 'minut': ('min', 1), 'minuten': ('min', 1), 'minutos': ('min', 1), //
  'км': ('km', 1), 'km': ('km', 1), 'километров': ('km', 1), 'километра': ('km', 1), 'mi': ('mi', 1), 'miles': ('mi', 1), //
  'л': ('l', 1), 'литр': ('l', 1), 'литра': ('l', 1), 'литров': ('l', 1), 'l': ('l', 1), 'мл': ('l', .001), 'ml': ('l', .001), //
  'стр': ('p', 1), 'страниц': ('p', 1), 'страницы': ('p', 1), 'стор': ('p', 1), 'сторінок': ('p', 1), 'pages': ('p', 1), 'page': ('p', 1), 'pagini': ('p', 1), 'stron': ('p', 1), 'seiten': ('p', 1), 'páginas': ('p', 1), 'paginas': ('p', 1), //
  'г': ('g', 1), 'гр': ('g', 1), 'грамм': ('g', 1), 'грамма': ('g', 1), 'граммов': ('g', 1), 'грам': ('g', 1), 'грамів': ('g', 1), 'g': ('g', 1), 'gr': ('g', 1), 'gram': ('g', 1), 'grams': ('g', 1), 'gramm': ('g', 1), 'grame': ('g', 1), 'gramów': ('g', 1), 'gramos': ('g', 1), //
  'ккал': ('kcal', 1), 'kcal': ('kcal', 1), 'раз': ('x', 1), 'раза': ('x', 1), 'times': ('x', 1), '%': ('%', 1),
};

/// Единица по слову: «минут» — `min`, «мл» — литры с множителем. Не единица — null.
(String unit, double factor)? unitOf(String word) => _units[foldText(word.trim().replaceAll('.', ''))];

/// Виды тренировок.
Set<String> get workoutGroups => _workouts.keys.toSet();

// слова, рядом с которыми число во фразе — скорее всего деньги. Предлоги («за», «for») стоят
// где угодно, их здесь нет
final _paid = {
  ..._bought.difference(_set('за на for por')),
  ..._set('вышло обошлось обошлась обошёлся скинулись скинулся скинулась скинул скинула стоило стоила стоил занял заняла вернул вернула заплатили отдали купили потратили оплатили счёт чек расход расходы трата траты'),
  ..._set('вийшло коштувало коштував скинулися заплатили віддав віддала віддали витратила витратили рахунок'),
  ..._set('cost costs split bill owed lent spend pay'),
  ..._set('costat costă ieșit împărțit cheltuială factură'),
  ..._set('kosztowało kosztował wyszło oddałem oddałam zapłaciliśmy zapłaciłam złożyliśmy wydałam rachunek'),
  ..._set('gekostet kostete kostet geteilt rechnung bezahlen'),
  ..._set('costó salió pagamos gastamos gastado pagado cuenta'),
};
// о чём ещё говорит фраза; для своего разбора эти слова слишком свободны
final _hints = <String, Set<String>>{
  'sleep': _set('проспал проспала выспался выспалась уснул уснула заснул заснула проспав проспала asleep adormit przespałem przespałam eingeschlafen durmiendo'),
  'workout': _set('пробежался пробежалась отжался отжалась потренировался потренировалась покатался покаталась проплыл проплыла прошёлся прошлась jogged cycled trained exercise'),
  'weight': _set('похудел похудела поправился поправилась скинул скинула сбросил сбросила набрал набрала взвесился взвесилась весы схуд схудла fat scale slăbit schudłem schudłam abgenommen zugenommen adelgacé'),
  'water': _set('выпил выпила випив випила drank băut wypiłem wypiłam getrunken bebí'),
  'steps': _set('шагомер находил находила прошагал прошагала walked'),
};
// числа, которые записью не бывают: время, дата с годом, телефон, буква с цифрой
final _notAmount = RegExp(r'\d{1,2}:\d{2}|\d{1,2}[./]\d{1,2}[./]\d{2,4}|\d{4}-\d{2}-\d{2}|\+\d[\d\s()-]{7,}|\d{7,}|(?<=\p{L})\d+|(?:19|20)\d{2}(?=\s*(?:г|год|рік|року|year)(?!\p{L}))', unicode: true);
final _sentences = RegExp(r'(?<=[.!?…])\s+');
// длиннее предложение делится: расшифровка голосового бывает одной строкой без точек
const _longSentence = 300;
// «заплатил штраф 500 лей»: столько слов — запись, больше — фраза
const _shortSpending = 4;

/// О чём фраза, судя по словам: по ним видно, стоит ли показывать её модели.
Set<String> _kindsOf(String line, Set<String> own) {
  final kinds = <String>{};
  for (final match in _token.allMatches(line)) {
    final word = match.group(0)!;
    if (_hasDigit.hasMatch(word) || word == ':' || word == '%') continue;
    if (_kindMemo.length > 20000) _kindMemo.clear();
    kinds.addAll(_kindMemo[word] ??= _kindsOfWord(word));
    if (own.isNotEmpty && own.contains(ownKey(word))) kinds.add(ownKey(word));
  }
  return kinds;
}

// слова в заметках повторяются, а сверка каждого со всеми таблицами дорогая
final _kindMemo = <String, Set<String>>{};
Set<String> _kindsOfWord(String word) {
  if (currencyOf(word) != null) return const {'money', 'income'};
  final folded = foldText(word);
  return {
    if (_in(_paid, folded) || _in(_income, folded) || _groupOf(_spending, folded) != null) ...const ['money', 'income'],
    ?metricOf(folded),
    ?_groupOf(_hints, folded),
  };
}

List<String> _pieces(String line) {
  if (line.length <= _longLine) return [line];
  final pieces = <String>[];
  for (final sentence in line.split(_sentences)) {
    var rest = sentence.trim();
    while (rest.length > _longSentence) {
      final comma = rest.lastIndexOf(', ', _longSentence), space = rest.lastIndexOf(' ', _longSentence);
      final cut = comma > 0 ? comma + 1 : (space > 0 ? space : _longSentence);
      pieces.add(rest.substring(0, cut).trim());
      rest = rest.substring(cut).trim();
    }
    if (rest.isNotEmpty) pieces.add(rest);
  }
  return pieces;
}

// куда складывается разбор заметки: записи, непонятое и названные моделью группы
class _Notebook {
  _Notebook(this.itemId, this.read, this.own);

  final String itemId;
  final Map<String, LineReading> read;
  final Set<String> own;
  final found = <Measure>[];
  final open = <String, OpenLine>{};
  final groups = <String, String>{};
  final used = <String>{};

  /// Строки раздела «Моя норма» — цели, а не записи.
  bool goals = false;

  /// Чем запись о съеденном сложена: 1 — строка «Итого», 2 — таблица по дням.
  final totals = Map<Measure, int>.identity();

  /// Съеденное за день, у которого в заметке есть итог, — одним этим итогом: строки приёмов
  /// пищи под таблицей посчитались бы второй раз.
  void settle() {
    final best = <(String, int, int, int), Measure>{};
    (String, int, int, int) dayOf(Measure one) => (one.key, one.at.year, one.at.month, one.at.day);
    for (final day in _liftDays) {
      if (found.any((one) => one.key == 'workout' && !one.goal && DateTime(one.at.year, one.at.month, one.at.day) == day)) continue;
      found.add(Measure(itemId: itemId, key: 'workout', value: 1, unit: 'x', group: 'gym', at: day));
    }
    for (final one in found) {
      final rank = totals[one];
      if (rank == null || one.goal) continue;
      final before = best[dayOf(one)];
      if (before == null || rank >= totals[before]!) best[dayOf(one)] = one;
    }
    if (best.isEmpty) return;
    // строка с продуктом дня, у которого есть итог, модели не нужна: ничего нового она не даст
    open.removeWhere((_, line) => line.kinds.every(nutrients.contains) && best[('calories', line.at.year, line.at.month, line.at.day)] != null);
    found.removeWhere((one) => !one.goal && best[dayOf(one)] != null && !identical(best[dayOf(one)], one));
  }

  final _liftDays = <DateTime>{};

  /// Упражнение — ещё и день тренировки, если о ней не сказано отдельно ([settle]).
  void _lifted(Measure one) {
    found.add(goals ? one.asGoal() : one);
    if (!goals) _liftDays.add(DateTime(one.at.year, one.at.month, one.at.day));
  }

  void line(String text, DateTime at) {
    for (final piece in _pieces(text)) {
      if (_hasDigit.hasMatch(piece)) _piece(piece, at, short: text.length <= _longLine);
    }
  }

  void _piece(String text, DateTime at, {required bool short}) {
    final own = <Measure>[];
    var missed = !short;
    if (short) {
      // «взвесилась, 80 кг»: по частям запятой смысл теряется
      if (_weighing(text, itemId, at) case final weight?) return found.add(goals ? weight.asGoal() : weight);
      if (_named(text, itemId, at) case final one?) return found.add(goals ? one.asGoal() : one);
      if (_strength(text, itemId, at) case final one?) return _lifted(one);
      // «ибупрофен 400 мг, 5 дней» — назначение, и по частям приёмом тоже не становится
      final taken = !_dosing.hasMatch(text);
      if (taken) {
        if (_dose(text, itemId, at) case final one?) return found.add(goals ? one.asGoal() : one);
      }
      // «давление 120/80, пульс 72»: пара уходит целиком, остальное — обычным порядком
      final (pair, unpaired) = _pressure(text, itemId, at);
      final (fuel, rest) = _fuel(unpaired, itemId, at);
      own.addAll([for (final one in [...pair, ?fuel]) goals ? one.asGoal() : one]);
      bool? whole;
      for (final clause in rest.split(_clauses)) {
        if (!_hasDigit.hasMatch(clause)) continue;
        if (_strength(clause.trim(), itemId, at) case final one?) {
          _lifted(one);
          continue;
        }
        if (taken ? _dose(clause.trim(), itemId, at) : null case final one?) {
          own.add(goals ? one.asGoal() : one);
          continue;
        }
        var said = _clause(clause, itemId, at);
        if (goals) {
          said = [for (final one in said) one.asGoal()];
        } else if (said.length == 1 && nutrients.contains(said.single.key) && (whole ??= _token.allMatches(text).any((word) => _in(_totalWords, foldText(word.group(0)!))))) {
          // «Итого: 800 ккал, белки 40 г»: слово одно, а итог — вся строка
          totals[said.single] = 1;
        }
        if (said.isEmpty && _hasDigit.hasMatch(clause.replaceAll(_notAmount, ' '))) missed = true;
        own.addAll(said);
      }
    } else {
      missed = _hasDigit.hasMatch(text.replaceAll(_notAmount, ' '));
    }
    final unknown = [for (final one in own) if (one.key == 'money' && one.group == 'other') one.label];
    if (!missed && unknown.isEmpty) return found.addAll(own);
    // отпечаток недёшев: у заметки без прочитанного он нужен только строке для модели
    late final stamp = lineStamp(text);
    final said = read.isEmpty ? null : read[stamp];
    if (said != null) {
      used.add(stamp);
      return _merge(own, said.records, at, phrase: said.answered && RegExp(r'\p{L}+', unicode: true).allMatches(text).length > _shortSpending);
    }
    found.addAll(own);
    final kinds = missed ? _kindsOf(text, this.own) : const {'money'};
    if (kinds.isEmpty) return;
    open[stamp] = OpenLine(stamp: stamp, text: text, at: at, kinds: kinds, label: missed || unknown.length != 1 ? null : unknown.single);
  }

  // свой разбор главнее: модель добавляет то, чего он не увидел, и группу незнакомой трате.
  // Незнакомую трату из целой фразы [phrase] она может и отменить: «Федя отдал за телефон
  // 9000 лей» — не моя, а короткое «штраф 500 лей» остаётся. Пропущенная строка не отменяет
  // ничего ([LineReading.answered])
  void _merge(List<Measure> own, List<ReadMeasure> records, DateTime at, {required bool phrase}) {
    final left = [...own];
    for (final one in records) {
      final same = left.indexWhere((said) => (said.value - one.value).abs() < .011);
      if (same < 0) {
        found.add(Measure(itemId: itemId, key: one.key, value: one.value, unit: one.unit, group: one.group, label: one.label, goal: one.goal, at: one.day ?? at));
        continue;
      }
      final said = left.removeAt(same);
      if (said.key != 'money' || said.group != 'other' || one.key != 'money' || one.group == null) {
        found.add(said);
        continue;
      }
      if (one.label.isNotEmpty && ownKey(one.label) == ownKey(said.label)) groups[ownKey(said.label)] = one.group!;
      found.add(said.regrouped(one.group!, label: one.label.isEmpty ? null : one.label, at: one.day));
    }
    for (final said in left) {
      // модель о трате промолчала: «подарок» остаётся в «Прочем» и в других заметках не спрашивается
      if (said.key == 'money' && said.group == 'other') {
        if (phrase) continue;
        groups.putIfAbsent(ownKey(said.label), () => 'other');
      }
      found.add(said);
    }
  }
}

final _token = RegExp(r'\d{1,3}(?:[ \u00a0\u202f]\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,]\d+)?|[\p{L}’]+|[%$€£₽₴:]', unicode: true);
final _clauses = RegExp(r'[;·]|,(?=\s)|\.(?=\s)|\s[—–]\s(?=\p{L})|\s(?:и|та|and|și|und|y)\s(?=[^,;]*\d)', unicode: true);
final _marker = RegExp(r'^\s*(?:>\s*)*(?:[-*+]|\d+[.)])\s+');
final _box = RegExp(r'^\[([ xX])\]\s+');
final _leadDate = RegExp(r'^(?:\*\*)?(\d{1,2})\.(\d{1,2})(?:\.(\d{2,4}))?(?:\*\*)?(?=$|[\s:,—–-])\s*[:,—–-]?\s*');
final _isoDate = RegExp(r'(\d{4})-(\d{2})-(\d{2})');
final _hasDigit = RegExp(r'\d');
// длиннее — проза, а не запись
const _longLine = 160;
const _longClause = 7;

DateTime? _date(int year, int month, int day) {
  final at = DateTime(year, month, day);
  return at.month == month && at.day == day ? at : null;
}

/// Когда заметку завели и когда правили в последний раз: между ними лежат даты дневника.
typedef NoteSpan = ({DateTime written, DateTime edited});

/// Год даты, записанной без года. Дневник ведут дальше дня, когда его завели, поэтому первой
/// годится дата между заведением и последней правкой; нет такой — ближайшая в прошлом.
DateTime? _inSpan(int month, int day, NoteSpan span) {
  final last = DateTime(span.edited.year, span.edited.month, span.edited.day + 1);
  final first = DateTime(span.written.year, span.written.month, span.written.day);
  for (var year = first.year; year <= last.year; year++) {
    final at = _date(year, month, day);
    if (at != null && !at.isBefore(first) && !at.isAfter(last)) return at;
  }
  final at = _date(last.year, month, day);
  return at == null || !at.isAfter(last) ? at : _date(last.year - 1, month, day) ?? at;
}

// день недели рядом с датой ничего не меняет: «22 декабря, вторник»
final _weekday = RegExp(
  r'^(?:понедельник|вторник|сред[ау]|четверг|пятниц[ау]|суббот[ау]|воскресенье|понеділок|вівторок|серед[ау]|четвер|пʼятниця|п’ятниця|субота|неділя|пн|вт|ср|чт|пт|сб|вс|нд|monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
  r'mon|tue|wed|thu|fri|sat|sun|luni|marți|miercuri|joi|vineri|sâmbătă|duminică|poniedziałek|wtorek|środa|czwartek|piątek|sobota|niedziela|montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag|lunes|martes|miércoles|jueves|viernes|sábado|domingo|de)$',
  caseSensitive: false,
);
final _dayInWords = RegExp(r'^[\p{L}\d\s.,’ʼ]{4,40}$', unicode: true);
final _dayNumber = RegExp(r'(?<!\d)\d{1,2}(?!\d)');
final _yearNumber = RegExp(r'(?<!\d)(?:19|20)\d{2}(?!\d)');

/// День словами отдельной строкой или перед двоеточием: «## 22 декабря», «Вторник, 22 декабря»,
/// «Dec 22, 2026», «22 декабря: вес 80». Отдаёт день и конец даты в строке.
(DateTime, int)? _dayWordsAt(String line, NoteSpan span) {
  final colon = line.indexOf(':');
  final head = (colon < 0 ? line : line.substring(0, colon)).replaceAll(RegExp(r'[*_]'), '').trim();
  if (!_dayInWords.hasMatch(head) || _dayNumber.allMatches(head).length != 1) return null;
  final (:from, :to, around: _, :rest) = periodIn(head.replaceAll(RegExp(r'[.,]'), ' '), span.edited);
  if (from == null || to == null || to.difference(from).inHours > 25 || !rest.every(_weekday.hasMatch)) return null;
  final at = _yearNumber.hasMatch(head) ? from : _inSpan(from.month, from.day, span);
  return at == null ? null : (at, colon < 0 ? line.length : colon + 1);
}

/// День, которым подписан раздел дневника, если строка — только дата: «## 22 декабря», «22.12».
DateTime? dayOfLine(String line, NoteSpan span) {
  final plain = line.replaceFirst(RegExp(r'^\s*#{1,6}\s+'), '').replaceAll(RegExp(r'[*_]{2}'), '').trim();
  final (day, end) = _dateAt(plain, span) ?? _dayWordsAt(plain, span) ?? (null, 0);
  return day != null && plain.substring(end).trim().isEmpty ? day : null;
}

/// Дата в начале строки: «12.10», «12.10.2025».
(DateTime, int)? _dateAt(String line, NoteSpan span) {
  final match = _leadDate.firstMatch(line);
  if (match == null) return null;
  final day = int.parse(match.group(1)!), month = int.parse(match.group(2)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final yearText = match.group(3);
  // «84.10» без года и без слов после — число, а не дата, его отсеет месяц; «7.5» остаётся датой
  final year = yearText == null ? null : int.parse(yearText) + (yearText.length == 2 ? 2000 : 0);
  final at = year == null ? _inSpan(month, day, span) : _date(year, month, day);
  return at == null ? null : (at, match.end);
}

bool _is(Set<String> words, Set<String> stems, String word) => words.contains(word) || stems.contains(stemOf(word));
final _stems = Expando<Set<String>>();
bool _in(Set<String> words, String word) => _is(words, _stems[words] ??= {for (final one in words) if (one.length > 3) stemOf(one)}, word);
String? _groupOf(Map<String, Set<String>> groups, String word) {
  for (final entry in groups.entries) {
    if (_in(entry.value, word)) return entry.key;
  }
  return null;
}

/// Группа траты по слову: «такси» — `transport`. Не знаем — null.
String? spendingGroupOf(String word) {
  final folded = foldText(word);
  final known = _groupOf(_spending, folded) ?? _groupOf(_spendingMore, folded);
  if (known != null) return known;
  final topics = topicsOfWord(folded);
  if (topics.length != 1) return null;
  return switch (topics.single) {
    Topic.groceries || Topic.cooking => 'food',
    Topic.home => 'home',
    Topic.car || Topic.travel => 'transport',
    Topic.health => 'health',
    Topic.films || Topic.music || Topic.books => 'fun',
    _ => null,
  };
}

/// Показатель по слову человека: «веса» — `weight`, «тренировок» — `workout`. Не знаем — null.
String? metricOf(String word) {
  final folded = foldText(word);
  return _groupOf(_metrics, folded) ?? (_groupOf(_workouts, folded) != null ? 'workout' : null);
}

/// Вид тренировки по слову: «бегал» — `run`. Не тренировка — null.
String? workoutGroupOf(String word) => _groupOf(_workouts, foldText(word));

/// «Заработал», «зарплата», «съел», «обед»: о чём вопрос, когда показатель не назван.
bool isIncomeWord(String word) => _in(_income, foldText(word));
bool isMealWord(String word) => _in(_meals, foldText(word));

/// «Итого», «total»: строка с итогом дня.
bool isTotalWord(String word) => _in(_totalWords, foldText(word));

/// Ключ своего показателя: одинаковый у «настроение» и «Настроения».
String ownKey(String label) => 'x:${stemOf(foldText(label.trim()))}';

class _Number {
  _Number(this.value, this.unit, this.from, this.to);
  final double value;
  final String? unit;
  final int from;
  final int to;
}

/// Все записи заметки. [written] — когда она написана, [properties] — её свойства шапки.
/// [edited] — когда её правили в последний раз.
List<Measure> measuresOf({required String itemId, required String title, required String body, required DateTime written, DateTime? edited, Map<String, Object?> properties = const {}}) =>
    measuresIn(itemId: itemId, title: title, body: body, written: written, edited: edited, properties: properties).found;

/// То же вместе с прочитанным моделью ([read], по [lineStamp]) и строками, которые она ещё не
/// видела. [own] — ключи своих показателей, по которым есть графики: слово из них во фразе
/// тоже повод спросить.
NoteMeasures measuresIn({
  required String itemId,
  required String title,
  required String body,
  required DateTime written,
  DateTime? edited,
  Map<String, Object?> properties = const {},
  Map<String, LineReading> read = const {},
  Set<String> own = const {},
}) {
  final daily = _isoDate.firstMatch(title);
  final day = (daily == null ? null : _date(int.parse(daily.group(1)!), int.parse(daily.group(2)!), int.parse(daily.group(3)!))) ?? written;
  final book = _Notebook(itemId, read, own);
  final found = book.found;
  for (final entry in properties.entries) {
    final value = switch (entry.value) {
      final num number => number.toDouble(),
      final String text when RegExp(r'^\s*\d+(?:[.,]\d+)?\s*$').hasMatch(text) => parseAmount(text.trim()),
      _ => null,
    };
    if (value != null) found.addAll(_clause('${entry.key}: $value', itemId, day));
  }
  if (!_hasDigit.hasMatch(title) && !_hasDigit.hasMatch(body)) return NoteMeasures(found: found);

  final span = (written: written, edited: edited == null || edited.isBefore(written) ? written : edited);
  _lines(body, day, span, book);
  book.settle();
  // заголовок обычно повторяет первую строку, а после правки текста хранит прежнее число:
  // берётся только то, чего в тексте нет
  if (daily == null && _hasDigit.hasMatch(title)) {
    final heading = _Notebook(itemId, read, own);
    _lines(title, day, span, heading);
    found.addAll([for (final one in heading.found) if (!found.any((said) => said.key == one.key)) one]);
    // обрезанная первая строка — не новая фраза
    final start = title.replaceAll('…', '').trim();
    if (!body.contains(start)) {
      book.open.addAll(heading.open);
      book.used.addAll(heading.used);
    }
  }
  return NoteMeasures(found: found, open: book.open.values.toList(), groups: book.groups, used: book.used, bare: found.isEmpty ? _bare(title, body, itemId, day) : null);
}

/// Вся заметка — «80 кг» или «сегодня 80 кг». Вес это или мешок цемента, видно только по
/// соседним записям: решает тот, кто видит их все.
Measure? _bare(String title, String body, String itemId, DateTime at) {
  final text = body.trim().isEmpty ? title.trim() : body.trim();
  if (text.contains('\n') || text.length > 40 || (title.trim().isNotEmpty && title.trim() != text)) return null;
  final said = _single(text);
  if (said == null || (said.unit != 'kg' && said.unit != 'lb') || !_human(said.value, said.unit)) return null;
  if (said.words.any((word) => !_light.contains(word) && !isServiceWord(word))) return null;
  return Measure(itemId: itemId, key: 'weight', value: said.value, unit: said.unit, at: at);
}

bool _human(double value, String? unit) => value >= 25 && value <= (unit == 'lb' ? 700 : 350);

/// Строка с одним числом: оно, его единица, слова и слово прямо перед числом.
({double value, String? unit, List<String> words, String? before})? _single(String text) {
  final tokens = [for (final match in _token.allMatches(text)) match.group(0)!];
  if (tokens.length > _longClause) return null;
  double? value;
  String? unit, before;
  final words = <String>[];
  for (var index = 0; index < tokens.length; index++) {
    final token = tokens[index];
    if (_hasDigit.hasMatch(token)) {
      if (value != null) return null;
      value = parseAmount(token);
      if (value == null) return null;
      before = index == 0 ? null : foldText(tokens[index - 1]);
      final next = index + 1 < tokens.length ? tokens[index + 1] : null;
      if (next != null && _units[foldText(next)] != null) {
        final (name, factor) = _units[foldText(next)]!;
        unit = name;
        value *= factor;
        index++;
      }
    } else if (token != ':') {
      words.add(foldText(token));
    }
  }
  return value == null ? null : (value: value, unit: unit, words: words, before: before);
}

/// «Взвесился на 80», «весы показали 80», «похудел до 80 кг». «Похудел на 5 кг» — не вес.
Measure? _weighing(String text, String itemId, DateTime at) {
  final said = _single(text);
  if (said == null || (said.unit != null && said.unit != 'kg' && said.unit != 'lb') || !_human(said.value, said.unit)) return null;
  final until = said.before != null && _until.contains(said.before);
  var about = false;
  for (final word in said.words) {
    if (_in(_weighIn, word) || (until && (_in(_slimmed, word) || (said.unit != null && _in(_slimmedKg, word))))) {
      about = true;
    } else if (!_light.contains(word) && !_weighLight.contains(word) && !isServiceWord(word)) {
      return null;
    }
  }
  return about ? Measure(itemId: itemId, key: 'weight', value: said.value, unit: said.unit ?? 'kg', at: at) : null;
}

// из чего сложены единицы анализов и счётчиков: «ммоль/л», «кВт·ч», «мм рт. ст.». Слово вне
// списка — не единица: «140 попугаев» записью не станет
const _unitParts = {
  'г': 'g', 'гр': 'g', 'g': 'g', 'мг': 'mg', 'mg': 'mg', 'мкг': 'mcg', 'mcg': 'mcg', 'µg': 'mcg', 'μg': 'mcg', 'ug': 'mcg', 'нг': 'ng', 'ng': 'ng', 'пг': 'pg', 'pg': 'pg', 'кг': 'kg', 'kg': 'kg', //
  'л': 'l', 'l': 'l', 'дл': 'dl', 'dl': 'dl', 'мл': 'ml', 'ml': 'ml', 'мкл': 'mcl', 'µl': 'mcl', 'μl': 'mcl', 'ul': 'mcl', //
  'моль': 'mol', 'mol': 'mol', 'ммоль': 'mmol', 'mmol': 'mmol', 'мкмоль': 'mcmol', 'µmol': 'mcmol', 'μmol': 'mcmol', 'umol': 'mcmol', 'нмоль': 'nmol', 'nmol': 'nmol', 'пмоль': 'pmol', 'pmol': 'pmol', //
  'ед': 'u', 'од': 'u', 'u': 'u', 'ме': 'iu', 'мо': 'iu', 'iu': 'iu', 'ui': 'iu', 'ie': 'iu', 'мме': 'miu', 'ммо': 'miu', 'miu': 'miu', 'мкме': 'mciu', 'мкмо': 'mciu', 'µiu': 'mciu', 'μiu': 'mciu', 'uiu': 'mciu', //
  'квт': 'kw', 'kw': 'kw', 'ч': 'h', 'h': 'h', 'час': 'h', 'год': 'h', 'std': 'h', 'godz': 'h', 'квтч': 'kwh', 'kwh': 'kwh', 'мин': 'min', 'хв': 'min', 'min': 'min', //
  'м': 'm', 'm': 'm', 'м²': 'm2', 'м2': 'm2', 'm²': 'm2', 'm2': 'm2', 'м³': 'm3', 'м3': 'm3', 'm³': 'm3', 'm3': 'm3', 'куб': 'm3', 'см': 'cm', 'cm': 'cm', 'мм': 'mm', 'mm': 'mm', //
  '10^9': '10^9', '10⁹': '10^9', '10^12': '10^12', '10¹²': '10^12', 'tab': 'tab', 'drop': 'drop', '100km': '100km', //
  '°c': '°c', '°с': '°c', '°f': '°f', 'мкм': 'mcm', 'µm': 'mcm', 'μm': 'mcm', 'фл': 'fl', 'fl': 'fl', 'бар': 'bar', 'bar': 'bar', 'атм': 'atm', 'atm': 'atm', 'psi': 'psi', //
};
final _namedLine = RegExp(r'^\*{0,2}(\p{L}[\p{L}\d()’-]*(?: [\p{L}(][\p{L}\d()’-]*){0,3})\*{0,2}\s*:\*{0,2}\s*(\d[\d \u00a0\u202f]*(?:[.,]\d+)?)\s*(%|10(?:\^\d{1,2}|[⁹¹²]{1,2})\s?/\s?\p{L}{1,3}|[°\p{L}µμ][\p{L}\d°²³µμ/·*.\s]{0,16})$', unicode: true);

/// Единица анализа или счётчика одним видом для всех языков: «ммоль/л» и «mmol/L» — `mmol/l`.
/// Простая («кг», «мин») сюда не относится, её знает [unitOf]. Не единица — null.
String? compoundUnitOf(String text) {
  final said = foldText(text.trim()).replaceAll('·', '*').replaceAllMapped(RegExp(r'\s*([/*])\s*'), (match) => match.group(1)!);
  if (RegExp(r'^(?:мм\.?\s*рт\.?\s*ст\.?|mm\s*hg)$').hasMatch(said)) return 'mmhg';
  final parts = <String>[];
  for (final part in said.split(RegExp(r'[/*]'))) {
    final known = _unitParts[part.replaceAll('.', '').trim()];
    if (known == null) return null;
    parts.add(known);
  }
  if (parts.isEmpty || parts.length > 2) return null;
  final joined = said.contains('/') ? parts.join('/') : parts.join();
  return parts.length == 1 && unitOf(text) != null ? null : joined;
}

/// Единица из [compoundUnitOf], а не простая.
bool isCompoundUnit(String unit) => unit == 'mmhg' || (unitOf(unit) == null && unit.split('/').every(_unitParts.containsValue));

const _cyrillicParts = {
  'g': 'г', 'mg': 'мг', 'mcg': 'мкг', 'ng': 'нг', 'pg': 'пг', 'kg': 'кг', 'l': 'л', 'dl': 'дл', 'ml': 'мл', 'mcl': 'мкл', 'mol': 'моль', 'mmol': 'ммоль', 'mcmol': 'мкмоль', 'nmol': 'нмоль', 'pmol': 'пмоль', //
  'u': 'ед', 'iu': 'МЕ', 'miu': 'мМЕ', 'mciu': 'мкМЕ', 'kw': 'кВт', 'h': 'ч', 'min': 'мин', 'm': 'м', 'm2': 'м²', 'm3': 'м³', 'cm': 'см', 'mm': 'мм', 'mcm': 'мкм', 'fl': 'фл', 'bar': 'бар', 'atm': 'атм', 'tab': 'таб.', 'drop': 'кап.', '100km': '100 км', //
};
const _latinParts = {'mcg': 'µg', 'mcl': 'µl', 'mcmol': 'µmol', 'u': 'U', 'iu': 'IU', 'miu': 'mIU', 'mciu': 'µIU', 'kw': 'kW', 'm2': 'm²', 'm3': 'm³', 'mcm': 'µm', 'fl': 'fL', 'tab': 'tab.', 'drop': 'gtt.', '100km': '100 km'};

/// Единица [compoundUnitOf] для человека: `mmol/l` — «ммоль/л» по-русски и «mmol/l» на прочих.
String compoundUnitText(String unit, {required bool cyrillic}) {
  switch (unit) {
    case 'mmhg':
      return cyrillic ? 'мм рт. ст.' : 'mmHg';
    case 'kwh':
      return cyrillic ? 'кВт·ч' : 'kWh';
    case '°c' || '°f':
      return unit.toUpperCase();
  }
  final names = {...cyrillic ? _cyrillicParts : _latinParts, '10^9': '10⁹', '10^12': '10¹²'};
  return [for (final part in unit.split('/')) names[part] ?? part].join('/');
}

/// «Гемоглобин: 140 г/л», «Счётчик горячей воды: 123,4 м³» — вся строка из названия, числа и
/// единицы, которой обычный разбор не знает. Так пишется и прочитанное с фото.
Measure? _named(String text, String itemId, DateTime at) {
  final match = _namedLine.firstMatch(text.trim());
  if (match == null) return null;
  final unit = match.group(3) == '%' ? '%' : compoundUnitOf(match.group(3)!);
  if (unit == null) return null;
  final digits = match.group(2)!.trim();
  // «0,012» — доля: три цифры после запятой здесь не тысячи
  final value = digits.startsWith('0') ? double.tryParse(digits.replaceAll(',', '.')) : parseAmount(digits);
  if (value == null) return null;
  final label = match.group(1)!;
  return Measure(itemId: itemId, key: ownKey(label), value: value, unit: unit, label: label, at: at);
}

final _pressureWords = _set('давление ад тиск ат pressure bp tensiune tensiunea ta ciśnienie rr blutdruck presión pa');
final _pair = RegExp(r'(?<![\d.,/])(\d{2,3})\s*(?:/|\s(?:на|over|la|na|zu|sobre|a)\s)\s*(\d{2,3})(?!\d|[.,/]\d)', unicode: true);

/// Давление: «120/80», «120 на 80» рядом со словом о давлении. Отдаёт пару и строку без неё.
(List<Measure>, String) _pressure(String text, String itemId, DateTime at) {
  final match = _pair.firstMatch(text);
  if (match == null) return (const [], text);
  final before = [for (final word in _token.allMatches(text.substring(0, match.start))) foldText(word.group(0)!)];
  final named = before.lastIndexWhere(_pressureWords.contains);
  // между словом и числами — ничего своего: «давление в шинах 120/80» не о человеке
  if (named < 0 || before.skip(named + 1).any((word) => word != ':' && !_light.contains(word))) return (const [], text);
  final high = double.parse(match.group(1)!), low = double.parse(match.group(2)!);
  if (high < 60 || high > 260 || low < 30 || low > 160 || low >= high) return (const [], text);
  Measure make(String key, double value) => Measure(itemId: itemId, key: key, value: value, at: at);
  return ([make('pressure', high), make('pressure_low', low)], text.replaceRange(match.start, match.end, ' '));
}

final _address = RegExp(r'(?:https?://|www\.)\S+');

void _lines(String text, DateTime day, NoteSpan span, _Notebook book) {
  final lines = withoutCode(text).replaceAll(_address, ' ').split('\n');
  var at = day;
  for (var index = 0; index < lines.length; index++) {
    final raw = lines[index];
    if (raw.contains('|') && index + 1 < lines.length && tableDivider.hasMatch(lines[index + 1])) {
      index = _table(lines, index, day, span, book);
      continue;
    }
    if (_heading.firstMatch(raw) case final heading?) {
      book.goals = _token.allMatches(heading.group(1)!).any((word) => _goalWords.contains(foldText(word.group(0)!)));
    }
    if (!_hasDigit.hasMatch(raw)) continue;
    // «22. Dezember» иначе потеряло бы число: оно похоже на номер пункта
    if (dayOfLine(raw, span) case final date?) {
      at = date;
      continue;
    }
    var line = raw.replaceFirst(RegExp(r'^\s*#{1,6}\s+'), '').replaceFirst(_marker, '').trim();
    final box = _box.firstMatch(line);
    if (box != null) {
      // невыполненный пункт — план, а не трата
      if (box.group(1) == ' ') continue;
      line = line.substring(box.end);
    }
    var when = at;
    if (_dateAt(line, span) ?? _dayWordsAt(line, span) case (final date, final end)) {
      line = line.substring(end);
      when = date;
      // дата отдельной строкой относится ко всем строкам под ней
      if (line.trim().isEmpty) {
        at = date;
        continue;
      }
    }
    book.line(line, when);
  }
}

final _heading = RegExp(r'^\s*#{1,6}\s+(.*)$');
// «Калории, ккал», «Белки (г)»: единица в шапке относится ко всем числам столбца
final _headUnit = RegExp(r'^(.*?)\s*[,(]\s*([\p{L}%]+)\.?\s*\)?$', unicode: true);

int _table(List<String> lines, int index, DateTime day, NoteSpan span, _Notebook book) {
  final header = [
    for (final cell in tableCells(lines[index]))
      if (_headUnit.firstMatch(cell) case final named? when unitOf(named.group(2)!) != null) (name: named.group(1)!, unit: named.group(2)!) else (name: cell, unit: ''),
  ];
  var row = index + 2;
  for (; row < lines.length && lines[row].contains('|'); row++) {
    final cells = tableCells(lines[row]);
    var at = day;
    int? dated;
    for (final (column, cell) in cells.indexed) {
      final iso = _isoDate.firstMatch(cell);
      final date = iso != null ? _date(int.parse(iso.group(1)!), int.parse(iso.group(2)!), int.parse(iso.group(3)!)) : _dateAt(cell, span)?.$1;
      // «7.5» под шапкой «Сон» — число: дата в таблице стоит в первом столбце или с годом
      if (date == null || (column > 0 && iso == null && '.'.allMatches(cell).length < 2)) continue;
      at = date;
      dated = column;
      break;
    }
    for (final (column, cell) in cells.indexed) {
      if (column == dated || column >= header.length || !RegExp(r'^\D{0,3}\d[\d\s.,]*\s*[\p{L}%$€£₽₴.]*$', unicode: true).hasMatch(cell)) continue;
      final (:name, :unit) = header[column];
      final said = _clause('$name: $cell${RegExp(r'\p{L}|%', unicode: true).hasMatch(cell) ? '' : ' $unit'}', book.itemId, at);
      if (book.goals) {
        book.found.addAll([for (final one in said) one.asGoal()]);
        continue;
      }
      book.found.addAll(said);
      // строка таблицы с датой — итог дня; без даты это могут быть приёмы пищи
      if (dated != null) {
        for (final one in said) {
          if (nutrients.contains(one.key)) book.totals[one] = 2;
        }
      }
    }
  }
  return row - 1;
}

List<Measure> _clause(String text, String itemId, DateTime at) {
  final tokens = [for (final match in _token.allMatches(text)) match.group(0)!];
  if (tokens.length > _longClause + 3) return const [];
  final numbers = <_Number>[];
  final words = <String>[];
  var colon = false;
  for (var index = 0; index < tokens.length; index++) {
    final token = tokens[index];
    if (_hasDigit.hasMatch(token)) {
      final value = parseAmount(token);
      if (value == null) return const [];
      final next = index + 1 < tokens.length ? foldText(tokens[index + 1]) : null;
      final before = index > 0 ? tokens[index - 1] : null;
      final currency = (next == null ? null : currencyOf(next)) ?? (before != null && r'$€£₽₴'.contains(before) ? currencyOf(before) : null);
      final unit = next == null || currency != null ? null : _units[next];
      if (currency != null) {
        final after = next != null && currencyOf(next) != null;
        numbers.add(_Number(value, currency, index, after ? index + 1 : index));
        if (after) index++;
      } else if (unit != null) {
        numbers.add(_Number(value * unit.$2, unit.$1, index, index + 1));
        index++;
      } else {
        numbers.add(_Number(value, null, index, index));
      }
    } else if (token == ':') {
      colon = true;
    } else if (!r'$€£₽₴%'.contains(token)) {
      words.add(token);
    }
  }
  if (numbers.isEmpty || words.isEmpty) return const [];
  var number = numbers.first;
  if (numbers.length == 2 && number.unit == 'h' && (numbers[1].unit == 'min' || numbers[1].unit == null) && numbers[1].value < 60) {
    // «1 ч 20 мин»
    number = _Number(number.value + numbers[1].value / 60, 'h', number.from, numbers[1].to);
  } else if (numbers.length > 1) {
    return const [];
  }
  final folded = [for (final word in words) foldText(word)];
  final (value, unit) = (number.value, number.unit);
  Measure make(String key, double amount, {String? unit, String? group, String label = '', bool goal = false}) =>
      Measure(itemId: itemId, key: key, value: amount, unit: unit, group: group, label: label, at: at, goal: goal);

  // цель: «цель 78», «цель по весу 78», «хочу весить 78»
  final wants = _wantWords.contains(folded.first);
  if (_goalWords.contains(folded.first) || wants || (folded.length == 2 && _goalWords.contains(folded.last))) {
    final rest = [for (final word in folded) if (!_goalWords.contains(word) && !_wantWords.contains(word) && !isServiceWord(word)) word];
    if (rest.isEmpty) return wants ? const [] : [make('', value, unit: unit, goal: true)];
    if (rest.length > 1) return const [];
    final key = metricOf(rest.single) ?? (wants ? null : ownKey(rest.single));
    return key == null ? const [] : [make(key, value, unit: unit, goal: true)];
  }

  final isMoney = unit != null && currencyOf(unit) != null;
  if (!isMoney) {
    for (final (index, word) in folded.indexed) {
      final key = _groupOf(_metrics, word);
      if (key == null) continue;
      // «жир 18 %» — доля в теле, а не съеденное
      if (nutrients.contains(key) && unit == '%') break;
      // «вес посылки 2 кг»: рядом слово о другом — запись не наша
      final others = [for (final (at, one) in folded.indexed) if (at != index && !_light.contains(one) && !isServiceWord(one)) one];
      if (others.isNotEmpty) return const [];
      final fits = switch (key) {
        'weight' => (unit == null || unit == 'kg' || unit == 'lb') && value >= 25 && value <= (unit == 'lb' ? 700 : 350),
        'sleep' => (unit == null || unit == 'h' || unit == 'min') && (unit == 'min' ? value / 60 : value) <= 24,
        'steps' => unit == null && value >= 100,
        'water' => unit == 'l' || (unit == null && colon),
        'pulse' => unit == null && value >= 25 && value <= 240,
        // одно число — это верхнее, и только подписанное: «давление 100» бывает и в насосе
        'pressure' => unit == null && colon && value >= 60 && value <= 260,
        // показание, а не «пробіг 10 км»: столько за раз не бегают
        'mileage' => (unit == null || unit == 'km' || unit == 'mi') && value >= 1000,
        'calories' => (unit == null || unit == 'kcal') && value <= 20000,
        'protein' || 'fat' || 'carbs' => (unit == null || unit == 'g') && value <= 2000,
        _ => true,
      };
      if (!fits) return const [];
      return [
        switch (key) {
          'weight' => make(key, value, unit: unit ?? 'kg', label: words[index]),
          'sleep' => make(key, unit == 'min' ? value / 60 : value, unit: 'h', label: words[index]),
          'water' => make(key, value, unit: 'l', label: words[index]),
          'mileage' => make(key, value, unit: unit ?? 'km', label: words[index]),
          'calories' => make(key, value, unit: 'kcal', label: words[index]),
          'protein' || 'fat' || 'carbs' => make(key, value, unit: 'g', label: words[index]),
          _ => make(key, value, label: words[index]),
        },
      ];
    }
    if (unit == 'kcal') {
      final eaten = folded.indexWhere((word) => _in(_meals, word) || _in(_totalWords, word));
      if (eaten >= 0 && folded.where((word) => !isServiceWord(word)).length <= 3) return [make('calories', value, unit: 'kcal', label: words[eaten])];
    }
    for (final (index, word) in folded.indexed) {
      final group = _groupOf(_workouts, word);
      if (group == null) continue;
      if (unit != null && !const {'h', 'min', 'km', 'mi'}.contains(unit)) return const [];
      if (unit == null && (folded.length > 1 || value > 600)) return const [];
      return [unit == 'h' ? make('workout', value * 60, unit: 'min', group: group, label: words[index]) : make('workout', value, unit: unit ?? 'min', group: group, label: words[index])];
    }
  }

  // деньги: с валютой — короткая запись, без валюты — только ясное слово и число за ним
  final income = folded.any((word) => _in(_income, word));
  final things = [for (final (index, word) in folded.indexed) if (!_bought.contains(word) && !isServiceWord(word) && !_in(_income, word)) (word, words[index])];
  if (isMoney) {
    if (folded.length > 5) return const [];
    if (income) return [make('income', value, unit: unit, group: 'other', label: things.isEmpty ? words.first : things.first.$2)];
    String? group;
    for (final (word, _) in things) {
      group ??= spendingGroupOf(word);
    }
    return [make('money', value, unit: unit, group: group ?? 'other', label: things.isEmpty ? words.first : things.first.$2)];
  }
  if (unit == null && number.to == tokens.length - 1 && folded.length <= 3) {
    if (income) return value < 10 ? const [] : [make('income', value, group: 'other', label: words.first)];
    for (final (word, label) in things) {
      final group = _groupOf(_spending, word);
      if (group != null && value >= 5 && !colon) return [make('money', value, group: group, label: label)];
    }
  }

  // своё: «настроение: 7», «чтение 30 стр» — только название, число и единица
  final names = [for (final (index, word) in folded.indexed) if (!_light.contains(word)) words[index]];
  if (names.isEmpty || names.length > 2 || (!colon && (unit == null || unit == 'kg'))) return const [];
  // «макароны 150 г», «Обед: рис 150 г» — порция, а не показатель
  if (unit == 'g' && (!colon || names.length > 1)) return const [];
  // «проспал аж 9 часов» — сон другими словами, а не свой показатель «проспал аж»
  if (!colon && folded.any((word) => _groupOf(_hints, word) != null)) return const [];
  final label = names.join(' ');
  return [make(ownKey(label), value, unit: unit, label: label)];
}
