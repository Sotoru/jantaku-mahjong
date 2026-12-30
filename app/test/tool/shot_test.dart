@Tags(['shot'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/main.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:jantaku_mahjong/ui/table.dart';
import 'package:material_ui/material_ui.dart';

// Renders the table mid-hand to /tmp for a visual check:
// `flutter test test/tool/shot_test.dart --update-goldens`.
void main() {
  for (final (name, size) in [
    ('desktop', const Size(1280, 800)),
    ('phone', const Size(844, 390)),
  ]) {
    testWidgets('table $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(lang: Lang.it, speed: BotSpeed.fast));
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const JantakuApp()),
      );
      c.read(gameProvider.notifier).startSolo(seed: 3, autoplay: true);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(MaterialPageRoute<void>(builder: (_) => const TableScreen()));
      await tester.pumpAndSettle();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pump();
      await expectLater(
        find.byType(TableScreen),
        matchesGoldenFile('/tmp/jantaku_$name.png'),
      );
      c.read(gameProvider.notifier).quit();
    });
  }
}
