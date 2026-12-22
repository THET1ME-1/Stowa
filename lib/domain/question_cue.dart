/// Вопрос к своим записям, который строка понимает сама, без ИИ и сети: «сколько потратил на
/// такси за месяц», «средний сон за неделю», «когда последний раз бегал». Непонятное слово —
/// и ответа нет: лучше промолчать, чем ответить не на то.
library;

import 'chart.dart' show sumsInDay, sumsUp;
import 'measures.dart';
import 'search_query.dart' show isServiceWord, periodIn;
import 'tally.dart';
import 'word_forms.dart';

Set<String> _set(String words) => {for (final word in words.split(' ')) if (word.isNotEmpty) foldText(word)};

final _howMuch = _set('сколько скільки how much many cât câtă câți câte ile wieviel wie viel viele cuánto cuánta cuántos cuántas');
final _when = _set('когда коли when când kiedy wann cuándo');
final _which = _set('какой какая какое какие каков какова каково який яка яке які which what whats care ce jaki jaka jakie welche welcher welches was cuál cuáles qué');
// начала слов: «средний», «средняя», «в среднем»
const _average = ['средн', 'середн', 'averag', 'mean', 'medi', 'sredni', 'durchschn', 'promedi'];
const _max = ['максим', 'наибольш', 'рекорд', 'найбільш', 'найвищ', 'maxim', 'highest', 'biggest', 'record', 'najwyzsz', 'najwieksz', 'maksym', 'rekord', 'hochst', 'grosst', 'max'];
const _min = ['миним', 'наименьш', 'мінім', 'найменш', 'найнижч', 'minim', 'lowest', 'smallest', 'najnizsz', 'najmniejsz', 'niedrigst', 'kleinst', 'min'];
// «самый большой вес», «cel mai mic»: сравнение двумя словами
final _most = _set('самый самая самое самые найбільший cel cea mai más');
final _big = _set('большой большая большое высокий высокая тяжёлый великий висока mare alto alta mayor');
final _small = _set('маленький маленькая маленькое низкий низкая лёгкий малий низька mic mică bajo baja menor');
final _times = _set('раз раза разів times ori razy mal veces');
final _lastTime = _set('последний последняя последнее последние крайний останній останнє остання last latest zuletzt letzte letztes letzten ultima ultimul ultimă oară data dată ostatni ostatnia ostatnio última último vez raz time');
final _spent = _set(
  'потратил потратила потратили трачу тратил тратила тратим ушло уходит траты трат расходы расходов деньги денег витратив витратила витрачаю пішло витрати витрат spend spent spending expenses money '
  'cheltuit cheltui cheltuieli cheltuiesc bani wydałem wydałam wydaję wydatki pieniędzy ausgegeben ausgebe ausgaben geld gasté gastado gasto gastos dinero',
);
// глаголы, по которым видно, о чём спрашивают, даже если показатель не назван
final _verbs = <String, Set<String>>{
  'income': _set('заработал заработала зарабатываю получаю заробив заробила заробляю earn earned earning câștigat câștig zarobiłem zarobiłam zarabiam verdient verdiene gané ganado gano'),
  'water': _set('выпил выпила пью пил пила випив випила drink drank drunk băut beau wypiłem wypiłam piję getrunken trinke bebí bebo bebido'),
  'calories': _set('ем ела ел съедаю їм їв їла eat eating mănânc jem esse como'),
  'weight': _set('взвешивался взвешивалась взвесился взвесилась зважувався зважувалась cântărit ważyłem ważyłam gewogen pesado'),
  'workout': _set('занимался занималась тренируюсь exercise exercised exerciţii ćwiczyłem ćwiczyłam trainiert entrené'),
};
// существительные тренировок: «сколько тренировок» — число, а «сколько пробежал» — километры
final _sessions = _set('тренировок тренировки пробежек пробежки заплывов занятий тренувань пробіжок workouts runs sessions antrenamente treningów trainings entrenamientos carreras');
// вопроса не меняют
final _light = _set(
  'я ты мы мой моя моё мои мне меня у было есть бывает обычно всего итого вообще всё время пока уже это в на за про '
  'мій моє мої мене my mine i me did do does have has had is was am are been it total overall all time ever usually '
  'eu am mea meu mele e este sunt total în moja mój moje mam jest był była było średnio ogółem łącznie '
  'ich mein meine meinen habe hab bin war ist es insgesamt so im am mi mis he ha es fue fui en total por al yo tengo '
  'weigh weighs hours часов часа години kilometers kilometres км km километров кілометрів kilometrów kilometer kilómetros калорий калорій kcal ккал',
);
final _perDay = RegExp(
  r'(?<!\p{L})(?:в\s+день|на\s+день|за\s+сутки|per\s+day|a\s+day|daily|pe\s+zi|na\s+dzień|dziennie|pro\s+tag|am\s+tag|täglich|al\s+día|por\s+día|diario)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

bool _starts(List<String> stems, String word) => stems.any((stem) => stem.length > 3 ? word.startsWith(stem) : word == stem);

/// [ownKeys] — ключи своих показателей, по которым записи есть; [spentOn] — ключи слов, на
/// которые человек уже записывал траты.
Tally? questionCue(String text, {required DateTime now, Set<String> ownKeys = const {}, Set<String> spentOn = const {}}) {
  if (text.length > 120 || text.contains('\n')) return null;
  final daily = _perDay.hasMatch(text);
  final (:from, :to, :around, :rest) = periodIn(text.replaceAll(_perDay, ' '), now);
  if (rest.isEmpty || rest.length > 12) return null;

  var much = false, when = false, which = false, times = false, average = daily, most = false, spent = false, meal = false, sessions = false, last = false;
  TallyHow? edge;
  final about = <String>{};
  final hinted = <String>{};
  final groups = <String>{};
  final things = <String>{};
  final (own, left) = ownNamed(rest, ownKeys);
  final consumption = saysConsumption(text);
  if (own != null) about.add(own);
  if (consumption) about.add('consumption');
  for (final raw in left) {
    if (consumption && isConsumptionWord(raw)) continue;
    final word = foldText(raw).replaceAll(RegExp('[’\']s\$'), '');
    if (RegExp(r'\d').hasMatch(word)) return null;
    if (_howMuch.contains(word)) {
      much = true;
    } else if (_when.contains(word)) {
      when = true;
    } else if (_which.contains(word)) {
      which = true;
    } else if (_times.contains(word)) {
      times = true;
    } else if (_starts(_average, word)) {
      average = true;
    } else if (_starts(_max, word)) {
      edge = TallyHow.max;
    } else if (_starts(_min, word)) {
      edge = TallyHow.min;
    } else if (_most.contains(word)) {
      most = true;
    } else if (_big.contains(word)) {
      edge = TallyHow.max;
    } else if (_small.contains(word)) {
      edge = TallyHow.min;
    } else if (_lastTime.contains(word)) {
      last = true;
    } else if (_spent.contains(word)) {
      spent = true;
    } else if (_verbs.entries.where((entry) => entry.value.contains(word)).firstOrNull?.key case final key?) {
      hinted.add(key);
    } else if (metricOf(raw) case final key?) {
      about.add(key);
      if (_sessions.contains(word)) sessions = true;
      // «тренировка» — любая, «бег» — только бег
      if (workoutGroupOf(raw) case final group? when key == 'workout' && group != 'gym') groups.add(group);
    } else if (ownByWord(raw, ownKeys) case final key?) {
      about.add(key);
    } else if (isIncomeWord(raw)) {
      about.add('income');
    } else if (isMealWord(raw) && spendingGroupOf(raw) == null) {
      meal = true;
    } else if (spendingGroupOf(raw) != null || spentOn.contains(ownKey(raw))) {
      things.add(raw);
    } else if (!_light.contains(word) && !isServiceWord(word)) {
      return null;
    }
  }
  if (!(much || when || which || average || edge != null)) return null;
  if (spent) about.add('money');
  // «сколько съел вчера» — калории, если другое не названо
  if (about.isEmpty && things.isEmpty) about.addAll(hinted.isEmpty && meal ? const {'calories'} : hinted);
  if (about.length != 1 || things.length > 1 || groups.length > 1) return null;
  final of = about.single;
  // «сколько раз» и «сколько тренировок» — счёт записей; «самый» без «большой» ничего не значит
  if (things.isNotEmpty && of != 'money') return null;
  if (most && edge == null && !last) return null;
  final state = !sumsInDay(of) && !sumsUp(of);
  final how = when
      ? TallyHow.when
      : times || (sessions && much)
      ? TallyHow.count
      : edge ??
            (average
                ? TallyHow.average
                : state
                // сон за неделю — средний, а вес — последний, что бы ни спросили
                ? (from != null && around == null && of != 'weight' ? TallyHow.average : TallyHow.last)
                : TallyHow.sum);
  // «какие траты» и «какая вода» — не вопрос о числе
  if (which && how == TallyHow.sum) return null;
  final thing = things.firstOrNull;
  return Tally(
    of: of,
    how: how,
    word: thing,
    group: thing == null ? groups.firstOrNull : spendingGroupOf(thing),
    from: from,
    to: to,
    around: how == TallyHow.last ? around : null,
  );
}

/// Похоже на вопрос: первое слово спрашивает или в конце знак вопроса. Тогда строка предлагает
/// «Спросить ИИ».
bool looksLikeQuestion(String text) {
  final trimmed = text.trim();
  final words = [for (final match in RegExp(r'\p{L}+', unicode: true).allMatches(trimmed)) foldText(match.group(0)!)];
  if (words.length < 2 || trimmed.contains('\n')) return false;
  return trimmed.endsWith('?') || _asking.contains(words.first);
}

final _asking = {
  ..._howMuch.difference(_set('much many wie viel viele')),
  ..._when,
  ..._set('какой какая какое какие где куда откуда кто что зачем почему чей чья який яка яке які де куди хто чому which what where who why care unde cine jaki jaka jakie gdzie kto dlaczego welche welcher welches wo wer warum wie cuál cuáles dónde quién qué'),
};
