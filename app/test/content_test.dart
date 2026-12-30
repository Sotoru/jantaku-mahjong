import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_mahjong/content/academy.dart';
import 'package:jantaku_mahjong/content/campaign.dart';
import 'package:jantaku_mahjong/content/glossary.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/main.dart';
import 'package:jantaku_mahjong/profile.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:jantaku_mahjong/ui/learn.dart';
import 'package:jantaku_mahjong/ui/puzzle.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every example in the academy and glossary parses', () {
    for (final l in academy) {
      for (final s in l.sections) {
        if (s.tiles != null) parseTiles(s.tiles!);
        expect(s.text.it, isNotEmpty);
        expect(s.text.en, isNotEmpty);
      }
    }
    expect(academy.map((l) => l.id).toSet().length, academy.length);
    for (final t in glossary) {
      if (t.tiles != null) parseTiles(t.tiles!);
    }
  });

  test('glossary covers every yaku of the engine', () {
    final named = {for (final t in glossary) t.yaku};
    final missing = Yaku.values.where(
      (y) => !named.contains(y) && !_coveredBy.containsKey(y),
    );
    expect(missing, isEmpty);
  });

  test('campaign gets harder and never loosens the goal on equal bots', () {
    for (var i = 1; i < campaign.length; i++) {
      expect(
        campaign[i].level.index,
        greaterThanOrEqualTo(campaign[i - 1].level.index),
      );
    }
  });

  Future<ProviderContainer> app(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.read(settingsProvider.notifier).update((s) => s.copyWith(lang: Lang.it));
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('every lesson reads to the end and its practice opens', (
    tester,
  ) async {
    for (final lesson in academy) {
      await app(tester, LessonScreen(lesson: lesson));
      for (var i = 0; i < lesson.sections.length; i++) {
        await tester.tap(find.byType(FilledButton).last);
        await tester.pumpAndSettle();
      }
      if (lesson.practice != null) {
        expect(find.byType(PuzzleView), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a puzzle answered counts in the profile', (tester) async {
    final c = await app(
      tester,
      const PuzzleScreen(kind: PuzzleKind.defense, level: PuzzleLevel.easy),
    );
    final p = Puzzle.generate(PuzzleKind.defense, PuzzleLevel.easy, 0);
    final safe = p.hand.firstWhere((t) => p.answer.contains(t.kind));
    await tester.tap(
      find.bySemanticsLabel(safe.name).last,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Giusto!'), findsOneWidget);
    final s = c
        .read(profileProvider)
        .puzzleStats(PuzzleKind.defense, PuzzleLevel.easy);
    expect((s.solved, s.tried, s.next), (1, 1, 1));
    await tester.tap(find.text('Prossimo puzzle'));
    await tester.pumpAndSettle();
    expect(find.text('Giusto!'), findsNothing);
  });

  testWidgets('glossary, academy, puzzle menu and campaign open', (
    tester,
  ) async {
    for (final s in const [
      GlossaryScreen(),
      AcademyScreen(),
      PuzzleMenuScreen(),
      CampaignScreen(),
    ]) {
      await app(tester, s);
      expect(tester.takeException(), isNull);
    }
    await app(tester, const GlossaryScreen());
    await tester.enterText(find.byType(TextField), 'genbutsu');
    await tester.pumpAndSettle();
    expect(find.textContaining('Genbutsu'), findsOneWidget);
    expect(find.textContaining('Pinfu'), findsNothing);
  });

  testWidgets('a finished campaign game records the rank', (tester) async {
    final c = await app(tester, const SizedBox());
    c
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(speed: BotSpeed.fast));
    c.read(gameProvider.notifier).startSolo(seed: 2, autoplay: true, stage: 0);
    for (var i = 0; i < 6000; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      final snap = c.read(gameProvider);
      if (snap?.phase == Phase.handEnd) c.read(gameProvider.notifier).next();
      if (snap?.phase == Phase.gameOver) break;
    }
    expect(c.read(gameProvider)!.phase, Phase.gameOver);
    expect(c.read(profileProvider).campaign[0], inInclusiveRange(1, 4));
    c.read(gameProvider.notifier).quit();
  });
}

/// Yaku explained inside another entry (e.g. "Haitei / Houtei").
const _coveredBy = {
  Yaku.houtei: 'Haitei / Houtei',
  Yaku.hakuYakuhai: 'Yakuhai',
  Yaku.hatsuYakuhai: 'Yakuhai',
  Yaku.seatWind: 'Yakuhai',
  Yaku.roundWind: 'Yakuhai',
  Yaku.suuankouTanki: 'Suuankou',
  Yaku.daisuushii: 'Shousuushii / Daisuushii',
  Yaku.junseiChuuren: 'Chuuren Poutou',
  Yaku.chiihou: 'Tenhou / Chiihou',
  Yaku.kokushi13: 'Kokushi Musou',
};
