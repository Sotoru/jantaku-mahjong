import 'package:jantaku_ai/src/rollout.dart';
import 'package:jantaku_ai/src/world.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:test/test.dart';

void main() {
  test('sampled worlds agree with the viewer at every own turn', () {
    var checked = 0, failed = 0;
    for (var seed = 0; seed < 60; seed++) {
      final k = Kyoku(KyokuSetup(seed: seed));
      final rng = Rng(seed);
      final views = [for (var s = 0; s < 4; s++) TableView(s)];
      var seen = 0;
      while (!k.ended) {
        for (; seen < k.events.length; seen++) {
          for (final v in views) {
            v.apply(k.events[seen].toJson(viewer: v.seat));
          }
        }
        final s = k.pendingSeats.first;
        if (s == k.turn && k.legal(s).any((c) => c is Discard)) {
          final w = sampleWorld(views[s], rng);
          if (w == null) {
            failed++;
          } else {
            final x = w.build()!;
            expect(x.hands[s], k.hands[s]);
            expect(x.legal(s), k.legal(s));
            for (var o = 0; o < 4; o++) {
              expect(x.hands[o].length, k.hands[o].length);
              expect(
                [for (final r in x.rivers[o]) r.tile],
                [for (final r in k.rivers[o]) r.tile],
              );
            }
            expect(x.tilesLeft, k.tilesLeft);
            checked++;
          }
        }
        k.apply(fastPolicy(k.legal(s), k.hands[s], rng));
      }
    }
    print("checked $checked, failed $failed");
    expect(checked, greaterThan(300));
    expect(failed / (checked + failed), lessThan(0.05));
  });
}
