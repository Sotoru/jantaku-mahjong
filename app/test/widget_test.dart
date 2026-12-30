import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/main.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:jantaku_mahjong/ui/table.dart';
import 'package:material_ui/material_ui.dart';

bool isNotDone(ProviderContainer c) {
  final p = c.read(gameProvider)?.phase;
  return p == Phase.playing || p == Phase.lobby;
}

void main() {
  testWidgets('menu shows in Italian and English', (tester) async {
    final c = ProviderContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    c.read(settingsProvider.notifier).update((s) => s.copyWith(lang: Lang.it));
    await tester.pumpAndSettle();
    expect(find.text('Gioca contro i bot'), findsOneWidget);
    c.read(settingsProvider.notifier).update((s) => s.copyWith(lang: Lang.en));
    await tester.pumpAndSettle();
    expect(find.text('Play vs bots'), findsOneWidget);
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
      c.read(gameProvider.notifier).startSolo(seed: 7, autoplay: true);
      await tester.pump();
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const TableScreen()));
      await tester.pumpAndSettle();
      for (var hand = 0; hand < 2; hand++) {
        for (var i = 0; i < 2000 && isNotDone(c); i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        await tester.pump();
        final snap = c.read(gameProvider)!;
        expect(snap.phase, isNot(Phase.playing));
        expect(snap.end, anyOf(isA<HandWon>(), isA<ExhaustiveDraw>()));
        expect(
          find.textContaining(RegExp('wins|Exhaustive draw|Game over')),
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

  for (final size in [const Size(1280, 800), const Size(800, 380)]) {
    testWidgets('a guided hand shows advice and judges moves at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c
          .read(settingsProvider.notifier)
          .update(
            (s) => s.copyWith(
              lang: Lang.en,
              speed: BotSpeed.fast,
              assist: Assist.guided,
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const JantakuApp()),
      );
      c.read(gameProvider.notifier).startSolo(seed: 5, autoplay: true);
      await tester.pump();
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(MaterialPageRoute<void>(builder: (_) => const TableScreen()));
      await tester.pumpAndSettle();
      // The autoplay bot acts at once, so the advice is gone by the next
      // frame; every judged move had one.
      for (var i = 0; i < 2000 && isNotDone(c); i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump();
      expect(c.read(gameProvider)!.verdicts, isNotEmpty);
      expect(find.textContaining('Tutor:'), findsOneWidget);
      expect(tester.takeException(), isNull);
      c.read(gameProvider.notifier).quit();
    });
  }

  testWidgets('an unfinished solo game resumes where it was', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    final game = c.read(gameProvider.notifier);
    game.startSolo(seed: 3, autoplay: true);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final before = c.read(gameProvider)!.view!.log.length;
    expect(before, greaterThan(10));
    await tester.pump(const Duration(seconds: 1));
    expect(await GameController.hasSaved(), isTrue);
    game.quit();
    await game.resumeSaved();
    await tester.pump();
    await tester.pump();
    final after = c.read(gameProvider)!.view!.log.length;
    expect(after, greaterThanOrEqualTo(before - 8));
    expect(c.read(gameProvider)!.seat, 0);
    game.quit();
  });
}
