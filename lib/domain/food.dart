/// Еда на фото: что узнала модель, калории и БЖУ на 100 г, вес упаковки или порции.
///
/// Приходит с прочитанным фото (`photo_reading.dart`). На фото бывает и полный холодильник,
/// поэтому съеденным это считается только по слову человека.
library;

class Food {
  const Food({required this.name, required this.kcal, required this.protein, required this.fat, required this.carbs, this.grams, this.served = false, this.label = false});

  final String name;

  /// На 100 г.
  final double kcal, protein, fat, carbs;

  /// Вес порции ([served]) на глаз или упаковки с этикетки; не видно — null.
  final double? grams;

  /// Еда на тарелке или в чашке: её сейчас едят. Иначе — продукт про запас: упаковка, фрукты,
  /// полка холодильника.
  final bool served;

  /// Калории и БЖУ прочитаны с этикетки, а не взяты обычными для такого продукта.
  final bool label;

  FoodSum eaten(double grams) => FoodSum(kcal * grams / 100, protein * grams / 100, fat * grams / 100, carbs * grams / 100);

  Map<String, Object?> toJson() => {'n': name, 'k': kcal, 'p': protein, 'f': fat, 'c': carbs, 'g': ?grams, if (served) 's': true, if (label) 'e': true};
}

class FoodSum {
  const FoodSum(this.kcal, this.protein, this.fat, this.carbs);

  static const none = FoodSum(0, 0, 0, 0);

  final double kcal, protein, fat, carbs;

  FoodSum operator +(FoodSum other) => FoodSum(kcal + other.kcal, protein + other.protein, fat + other.fat, carbs + other.carbs);
}

/// Продуктов с одного снимка не больше: дальше это витрина магазина.
const _foodLimit = 20;

/// Сколько чего съедено, если человек веса не назвал: порция с тарелки или обычная порция из
/// упаковки, но не вся она.
double usualPortion(Food food) => switch (food.grams) {
  null => 100,
  final grams when food.served => grams,
  final grams => grams < 150 ? grams : 150,
};

/// Правило для модели. [lang] — язык приложения: у фото без подписи «языка заметки» нет, и
/// модель отвечала по-русски, как сам вопрос.
String foodRule(String lang) =>
    '''
- food — еда и напитки, которые видно на самом фото: каждый продукт или блюдо отдельно. Нет еды, фото с меню, чеком, рекламой, рецептом или рисунком — пустой список.
  name — коротко, на языке с кодом «$lang», с маркой, если она видна. served — true только у еды, которую сейчас едят: на тарелке, в миске, в чашке, в руке. Всё остальное — false: упаковки, бутылки, фрукты и овощи, продукты в холодильнике, на полке и в магазине, даже если они лежат на блюде.
  kcal, protein, fat, carbs — на 100 г: с этикетки, если её видно, иначе обычные значения для такого продукта. label — true, только если калории прочитаны с этикетки на этом фото.
  grams — у served вес порции по твоей оценке; у остального только вес, написанный на упаковке, а не видно его — null.''';

Map<String, Object?> foodSchema() => {
  'type': 'array',
  'items': {
    'type': 'object',
    'properties': {
      'name': {'type': 'string'},
      'served': {'type': 'boolean'},
      'label': {'type': 'boolean'},
      'grams': {
        'type': ['number', 'null'],
      },
      for (final name in const ['kcal', 'protein', 'fat', 'carbs']) name: {'type': 'number'},
    },
    'required': ['name', 'served', 'label', 'grams', 'kcal', 'protein', 'fat', 'carbs'],
    'additionalProperties': false,
  },
};

/// Проверенный ответ модели. Невозможное (больше 950 ккал или 100 г белка на 100 г) отбрасывается.
List<Food> parseFood(Object? raw) {
  final found = <Food>[];
  for (final one in raw is List ? raw : const []) {
    if (found.length == _foodLimit) break;
    if (one is! Map) continue;
    double? number(String name, double most) => one[name] is num && (one[name] as num) >= 0 && (one[name] as num) <= most ? (one[name] as num).toDouble() : null;
    final name = one['name'] is String ? (one['name'] as String).trim() : '';
    final (kcal, protein, fat, carbs) = (number('kcal', 950), number('protein', 100), number('fat', 100), number('carbs', 100));
    if (name.isEmpty || kcal == null || protein == null || fat == null || carbs == null || protein + fat + carbs > 105) continue;
    final grams = number('grams', 20000);
    found.add(
      Food(
        name: name.length > 80 ? name.substring(0, 80) : name,
        kcal: kcal,
        protein: protein,
        fat: fat,
        carbs: carbs,
        grams: grams == null || grams < 1 ? null : grams,
        served: one['served'] == true,
        label: one['label'] == true,
      ),
    );
  }
  return found;
}

/// Еда из сохранённого ([Food.toJson]).
List<Food> unpackFood(List<Object?> raw) => parseFood([
  for (final one in raw)
    if (one is Map) {'name': one['n'], 'kcal': one['k'], 'protein': one['p'], 'fat': one['f'], 'carbs': one['c'], 'grams': one['g'], 'served': one['s'] == true, 'label': one['e'] == true},
]);

/// Поручение «Я это съел»: числа уже посчитаны, модели остаётся найти дневник и вписать их.
String eatenRequest(List<({Food food, double grams})> eaten) {
  String n(double value) => value < 10 ? value.toStringAsFixed(1).replaceFirst('.0', '') : '${value.round()}';
  String line(FoodSum sum) => '${n(sum.kcal)} ккал, белки ${n(sum.protein)} г, жиры ${n(sum.fat)} г, углеводы ${n(sum.carbs)} г';
  final all = eaten.fold(FoodSum.none, (sum, one) => sum + one.food.eaten(one.grams));
  return [
    'Я это съел сейчас, запиши в дневник питания. Числа уже посчитаны, не меняй их:',
    for (final (:food, :grams) in eaten) '- ${food.name}, ${n(grams)} г: ${line(food.eaten(grams))}',
    if (eaten.length > 1) 'Всего: ${line(all)}',
  ].join('\n');
}
