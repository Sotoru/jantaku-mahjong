import 'dart:convert';

import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

import 'fuzz_test.dart' show randomHand;

void main() {
  test('hand-end events survive a JSON round trip', () {
    var wins = 0;
    for (var seed = 0; seed < 300; seed++) {
      final e = randomHand(seed).events.last;
      final j = jsonDecode(jsonEncode(e.toJson(viewer: 1)));
      final back = handEndFromJson(j as Map<String, Object?>)!;
      expect(
        jsonEncode(back.toJson()),
        jsonEncode(e.toJson()),
        reason: '$seed',
      );
      if (back case HandWon(:final scores)) {
        wins++;
        expect(scores.first.hasYaku, isTrue);
      }
    }
    expect(wins, greaterThan(0));
  });
}
