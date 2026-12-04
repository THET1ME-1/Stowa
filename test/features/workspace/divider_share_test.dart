import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';

/// Граница двух окон тянется только до того, где окно ещё не уже обещанного делением:
/// ревью 04.12.2026 — на iPad 744 палец ужимал окно до 108 точек, и вёрстка в нём лезла
/// за край на 227 точек.
void main() {
  test('пара 720 точек: окно не уже 320, сколько ни тяни', () {
    expect(dividerShare(0.05, pair: 720, min: 320), closeTo(320 / 720, 1e-9));
    expect(dividerShare(0.95, pair: 720, min: 320), closeTo(400 / 720, 1e-9));
    expect(dividerShare(0.5, pair: 720, min: 320), 0.5);
  });

  test('пара уже двух наименьших окон — граница стоит посередине', () {
    expect(dividerShare(0.1, pair: 500, min: 320), 0.5);
    expect(dividerShare(0.9, pair: 500, min: 320), 0.5);
  });
}
