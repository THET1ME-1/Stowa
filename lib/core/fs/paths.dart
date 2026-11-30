/// Пути файлов Stowa: всегда со слешами, как на Android и iPhone, и в браузере тоже.
///
/// Импортировать вместо `package:path` (`import '…/core/fs/paths.dart' as p;`), вызовы те же.
/// В браузере `package:path` по умолчанию считает пути адресами сайта: имя
/// «Meeting: review.md» там — адрес со схемой «Meeting:», и `join(папка, имя)`
/// выбрасывал папку. Сверка падала на таком файле, и в базу не ложилась ни одна
/// заметка (30.11.2026). Тест `test/core/fs/paths_test.dart` следит, чтобы
/// `package:path` не брали мимо этого файла.
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as path;

// текущая папка — как была: на телефоне настоящая, в браузере корень его файловой системы
final _context = path.Context(style: path.Style.posix, current: kIsWeb ? '/' : path.current);

/// Для мест, где стиль уже был задан явно (`p.posix.basename`): тот же POSIX.
final posix = _context;

const separator = '/';

final join = _context.join;
final joinAll = _context.joinAll;
final split = _context.split;
final normalize = _context.normalize;
final relative = _context.relative;
final isAbsolute = _context.isAbsolute;
final isWithin = _context.isWithin;
final equals = _context.equals;
final basename = _context.basename;
final basenameWithoutExtension = _context.basenameWithoutExtension;
final dirname = _context.dirname;
final extension = _context.extension;
final setExtension = _context.setExtension;
final withoutExtension = _context.withoutExtension;
