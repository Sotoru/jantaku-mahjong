import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

import 'fuzz_test.dart' show randomHand;

/// Every seat's view, rebuilt from its redacted events, matches the engine.
void main() {
  test('views rebuilt from redacted events match the engine', () {
    for (var seed = 0; seed < 300; seed++) {
      final k = randomHand(seed);
      for (var seat = -1; seat < 4; seat++) {
        final v = TableView(seat);
        for (final e in k.events) {
          v.apply(e.toJson(viewer: seat));
        }
        final why = 'seed $seed seat $seat';
        if (seat >= 0) expect(v.hand, k.hands[seat], reason: why);
        for (var s = 0; s < 4; s++) {
          expect(
            [for (final m in v.melds[s]) m.toJson()],
            [for (final m in k.melds[s]) m.toJson()],
            reason: why,
          );
          expect(
            [for (final d in v.river(s)) (d.tile, d.calledAway)],
            [for (final r in k.rivers[s]) (r.tile, r.calledAway)],
            reason: why,
          );
          expect(v.isRiichi(s), k.isRiichi(s), reason: why);
        }
        expect(v.doraIndicators, k.doraIndicators, reason: why);
        expect(v.tilesLeft, k.tilesLeft, reason: why);
        expect(v.scores, k.scores, reason: why);
        expect(v.ended, isTrue);
      }
    }
  });
}
