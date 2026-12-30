import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/main.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:jantaku_mahjong/ui/table.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('menu shows in Italian and English', (tester) async {
    final c = ProviderContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    c.read(settingsProvider.notifier).update((s) => s.copyWith(lang: Lang.it));
    await tester.pumpAndSettle();
    expect(find.text('Nuova partita'), findsOneWidget);
    c.read(settingsProvider.notifier).update((s) => s.copyWith(lang: Lang.en));
    await tester.pumpAndSettle();
    expect(find.text('New game'), findsOneWidget);
  });

  for (final size in [const Size(1280, 800), const Size(800, 380)]) {
    testWidgets('bots play whole hands on the table at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(lang: Lang.en, speed: BotSpeed.fast));
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const JantakuApp()),
      );
      c.read(gameProvider.notifier).start(seed: 7, autoplay: true);
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const TableScreen()));
      await tester.pumpAndSettle();
      for (var hand = 0; hand < 2; hand++) {
        for (
          var i = 0;
          i < 2000 && c.read(gameProvider)!.phase == Phase.playing;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        final snap = c.read(gameProvider)!;
        expect(snap.phase, isNot(Phase.playing));
        expect(snap.end, anyOf(isA<HandWon>(), isA<ExhaustiveDraw>()));
        expect(
          find.textContaining(RegExp('wins|Exhaustive draw')),
          findsWidgets,
        );
        expect(tester.takeException(), isNull);
        if (snap.phase == Phase.gameOver) break;
        await tester.tap(find.text('Next hand'));
        await tester.pump();
      }
      c.read(gameProvider.notifier).quit();
    });
  }
}
