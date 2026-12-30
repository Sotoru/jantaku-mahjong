import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_mahjong/data/sync.dart';
import 'package:jantaku_mahjong/net/sync_server.dart';
import 'package:jantaku_mahjong/net/ws_link.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart' show memoryLinks;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_mahjong/data/db.dart';
import 'package:jantaku_mahjong/data/record.dart';
import 'package:jantaku_mahjong/data/store.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/main.dart';
import 'package:jantaku_mahjong/settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  dataTests();
  screenTests();
  testWidgets('a solo game is recorded hand by hand', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    c
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(speed: BotSpeed.fast, assist: Assist.coach));
    final game = c.read(gameProvider.notifier);
    game.startSolo(seed: 7, autoplay: true);
    for (
      var i = 0;
      i < 3000 && c.read(gameProvider)?.phase != Phase.handEnd;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    final store = c.read(storeProvider);
    final hands = await tester.runAsync(() async {
      final g = await store.games();
      expect(g, hasLength(1));
      expect(g.single.mode, 'solo');
      return store.handsOf(g.single.uid);
    });
    expect(hands, hasLength(1));
    final h = hands!.single;
    expect(h.log, contains('"seed"'));
    final verdicts = review(h, 0);
    expect(verdicts, isNotEmpty);
    game.quit();
  });
}

Store _memStore() => Store(
  AppDb(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  ),
);

Future<void> _addGame(Store s, String uid, {int? rank}) async {
  await s.putGame(
    GamesCompanion.insert(
      uid: uid,
      owner: await s.player(),
      started: DateTime(2026),
      mode: 'solo',
      length: 'tonpuusen',
      botLevel: 'advanced',
      seat: 0,
      names: '["A","B","C","D"]',
      finalScores: Value(rank == null ? null : '[30000,25000,25000,20000]'),
      rank: Value(rank),
    ),
  );
  await s.putHand(
    HandsCompanion.insert(
      game: uid,
      idx: 0,
      result: 'ron',
      delta: 3900,
      riichi: true,
      opened: false,
      tenpai: true,
      yaku: '["riichi"]',
      log: '[]',
      decisions: '[]',
    ),
  );
}

void dataTests() {
  test(
    'export then import into another device merges without duplicates',
    () async {
      final a = _memStore(), b = _memStore();
      await _addGame(a, 'g1', rank: 1);
      await _addGame(a, 'g2');
      await a.putDoc('profile', {
        'lessons': ['tiles'],
        'puzzles': {
          'waits/easy': [3, 2, 3],
        },
        'campaign': {'0': 2},
      });
      await _addGame(b, 'g3', rank: 4);
      await b.putDoc('profile', {
        'lessons': ['hand'],
        'puzzles': {
          'waits/easy': [5, 1, 5],
        },
        'campaign': {'0': 1, '1': 3},
      });
      final dump =
          jsonDecode(jsonEncode(await a.exportAll())) as Map<String, Object?>;
      expect(await b.importAll(dump, samePlayer: true), 2);
      expect(await b.importAll(dump, samePlayer: true), 0);
      expect((await b.games()).length, 3);
      final st = await b.stats();
      expect(st.games, 2);
      expect(st.hands, 3);
      expect(st.wins, 3);
      final p = (await b.doc('profile'))!;
      expect(p['lessons'], unorderedEquals(['tiles', 'hand']));
      expect((p['puzzles'] as Map)['waits/easy'], [5, 2, 5]);
      expect(p['campaign'], {'0': 1, '1': 3});
    },
  );

  test("someone else's games stay theirs", () async {
    final a = _memStore(), b = _memStore();
    await _addGame(a, 'g1', rank: 1);
    await b.importAll(await a.exportAll(), samePlayer: false);
    expect((await b.stats()).games, 0);
    expect((await b.stats(owner: await a.player())).games, 1);
    expect(await b.doc('profile'), isNull);
  });

  test('two devices sync over a link both ways', () async {
    final a = _memStore(), b = _memStore();
    await _addGame(a, 'g1', rank: 1);
    await _addGame(b, 'g2', rank: 2);
    final (la, lb) = memoryLinks();
    final r = await Future.wait([
      syncOver(la, a, samePlayer: true, expect: '123456'),
      syncOver(lb, b, samePlayer: true, code: '123456'),
    ]);
    expect(r, [1, 1]);
    expect((await a.games()).length, 2);
    expect((await b.games()).length, 2);
  });

  test('sync runs over a real WebSocket to a waiting device', () async {
    final a = _memStore(), b = _memStore();
    await _addGame(a, 'g1', rank: 1);
    final server = await SyncServer.start(name: 'test');
    final uri = Uri(
      scheme: 'ws',
      host: '127.0.0.1',
      port: server.port,
      path: '/sync',
    );
    final waiting = server.next.then(
      (l) => syncOver(l, a, samePlayer: true, expect: '424242'),
    );
    final n = await syncOver(
      await WsLink.connect(uri),
      b,
      samePlayer: true,
      code: '424242',
    );
    expect(n, 1);
    expect(await waiting, 0);
    await server.stop();
  });

  test('a wrong code syncs nothing', () async {
    final a = _memStore(), b = _memStore();
    await _addGame(a, 'g1', rank: 1);
    final (la, lb) = memoryLinks();
    final r = await Future.wait([
      syncOver(
        la,
        a,
        samePlayer: true,
        expect: '123456',
      ).then<Object>((v) => v, onError: (Object e) => e),
      syncOver(
        lb,
        b,
        samePlayer: true,
        code: '000000',
      ).then<Object>((v) => v, onError: (Object e) => e),
    ]);
    expect(r, everyElement(isA<SyncError>()));
    expect(await b.games(), isEmpty);
  });

  test('old progress in shared_preferences moves to the database', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('profile', '{"lessons":["tiles"]}');
    final s = _memStore();
    await s.migrateFromPrefs();
    expect((await s.doc('profile'))!['lessons'], ['tiles']);
    expect(await prefs.getString('profile'), isNull);
  });

  test('settings survive a restart and ignore unknown values', () {
    final s = Settings.fromJson(
      const Settings(lang: Lang.it, kanji: false).toJson()..['speed'] = 'warp',
    );
    expect(s.lang, Lang.it);
    expect(s.kanji, isFalse);
    expect(s.speed, BotSpeed.normal);
  });
}

void screenTests() {
  testWidgets('stats, history and replay of a recorded game', (tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const JantakuApp()),
    );
    c
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            lang: Lang.en,
            speed: BotSpeed.fast,
            assist: Assist.coach,
          ),
        );
    final game = c.read(gameProvider.notifier);
    game.startSolo(seed: 7, autoplay: true);
    for (
      var i = 0;
      i < 3000 && c.read(gameProvider)?.phase != Phase.handEnd;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
    game.quit();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile and data'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hands played'), findsOneWidget);
    await tester.tap(find.text('History'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('unfinished'), findsOneWidget);
    await tester.tap(find.textContaining('Solo'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_circle_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next decision'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Next decision'), findsOneWidget);
    expect(find.textContaining(': '), findsWidgets);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(Slider))).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byIcon(Icons.play_circle_outline).first))
        .pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backup & sync'));
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Wait for the other device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
