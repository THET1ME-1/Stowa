/// Похожа ли строка на поручение: первое слово — просьба сделать («составь», «распиши»,
/// «make», «plan») или поправить записанное («отметь», «удали», «rename»). Тогда строка предлагает «Сделать через ИИ» рядом с «Закинуть».
/// Без ИИ, по таблице глаголов семи языков интерфейса.
library;

import 'word_forms.dart' show foldText;

// повелительное наклонение глаголов «сделать что-то за меня»; сверка без знаков над буквами
const _askVerbs = {
  // ru
  'составь', 'создай', 'сделай', 'собери', 'распиши', 'придумай', 'напиши', 'подбери', 'спланируй', 'распланируй',
  'сгенерируй', 'набросай', 'подготовь', 'перечисли', 'разбей', 'сформируй', 'предложи', 'сочини', 'посчитай', 'подсчитай',
  // uk
  'склади', 'створи', 'зроби', 'збери', 'розпиши', 'підбери', 'сплануй', 'підготуй', 'сформуй', 'запропонуй', 'порахуй',
  // en
  'make', 'create', 'write', 'plan', 'draft', 'generate', 'compose', 'prepare', 'suggest', 'outline', 'summarize', 'summarise',
  'brainstorm', 'compile',
  // ro
  'fa', 'creeaza', 'scrie', 'alcatuieste', 'planifica', 'pregateste', 'genereaza', 'propune', 'compune', 'redacteaza',
  // pl
  'zrob', 'stworz', 'utworz', 'napisz', 'zaplanuj', 'przygotuj', 'wygeneruj', 'zaproponuj', 'uloz', 'rozpisz', 'policz',
  // de
  'erstelle', 'mach', 'mache', 'schreib', 'schreibe', 'plane', 'entwirf', 'generiere', 'bereite', 'stell', 'stelle', 'schlage',
  // es («planifica» — как у румынского, стоит выше)
  'haz', 'crea', 'escribe', 'planea', 'prepara', 'genera', 'propon', 'sugiere', 'redacta', 'arma', 'organiza',

  // поправить и удалить записанное: ru
  'добавь', 'допиши', 'дополни', 'удали', 'убери', 'сотри', 'отметь', 'вычеркни', 'исправь', 'поправь', 'замени', 'измени',
  'переименуй', 'переложи', 'перенеси', 'объедини', 'сократи', 'переведи', 'перепиши', 'обнови', 'разложи',
  // uk («перенеси», «допиши», «дополни» — как у русского)
  'додай', 'доповни', 'видали', 'прибери', 'познач', 'викресли', 'виправ', 'заміни', 'зміни', 'перейменуй', 'переклади', 'скороти', 'онови',
  // en
  'add', 'append', 'delete', 'remove', 'mark', 'rename', 'replace', 'move', 'merge', 'combine', 'translate', 'shorten', 'rewrite', 'update', 'edit',
  // ro
  'adauga', 'sterge', 'elimina', 'bifeaza', 'redenumeste', 'inlocuieste', 'corecteaza', 'muta', 'traduce', 'scurteaza', 'combina', 'modifica',
  // pl
  'dodaj', 'dopisz', 'usun', 'skasuj', 'zaznacz', 'odznacz', 'wykresl', 'popraw', 'zamien', 'zmien', 'przenies', 'polacz', 'skroc', 'przetlumacz',
  // de
  'fuge', 'losche', 'entferne', 'markiere', 'streiche', 'ersetze', 'verschiebe', 'benenne', 'korrigiere', 'ubersetze', 'kurze', 'erganze',
  // es («elimina», «combina», «traduce», «modifica» — как у румынского)
  'anade', 'agrega', 'borra', 'quita', 'marca', 'tacha', 'cambia', 'mueve', 'corrige', 'reemplaza', 'renombra', 'acorta',
};

final _firstWord = RegExp(r'^[\s\p{P}]*([\p{L}]+)', unicode: true);

/// Первое слово — просьба, и за ним есть что делать: «составь список дел», но не голое «составь».
bool looksLikeAsk(String text) {
  final match = _firstWord.firstMatch(text);
  if (match == null) return false;
  if (text.substring(match.end).trim().isEmpty) return false;
  return _askVerbs.contains(foldText(match.group(1)!));
}
