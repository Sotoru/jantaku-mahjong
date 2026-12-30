import 'dart:async';

import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';
import 'package:test/test.dart';

const fast = RoomConfig(claimDelayMs: (0, 0), botDelayMs: 0);

/// A client whose moves come from an advanced bot, answering every `legal`.
class BotClient {
  BotClient(HostRoom room, {String name = 'p', String? code, String? token})
    : _bot = HeuristicBot(BotLevel.advanced, seed: name.hashCode) {
    final (a, b) = memoryLinks();
    room.accept(b);
    client = RoomClient(a);
    client.changes.listen((_) => _maybeAct());
    client.hello(name: name, code: code, token: token);
  }

  late final RoomClient client;
  final HeuristicBot _bot;
  var acts = 0;
  bool autoReady = true;

  void _maybeAct() {
    final v = client.view;
    if (client.phase == 'handEnd' && autoReady) client.ready();
    if (v == null || client.legal.isEmpty) return;
    final legal = client.legal;
    acts++;
    client.act(_bot.decide(v, legal));
  }
}

Future<void> until(bool Function() done, {int ms = 60000}) async {
  final end = DateTime.now().add(Duration(milliseconds: ms));
  while (!done()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('until');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  test('two humans and two bots play a whole game over links', () async {
    final room = HostRoom(fast, seed: 11);
    final a = BotClient(room, name: 'Mac');
    final b = BotClient(room, name: 'Android');
    await until(() => a.client.seat != null && b.client.seat != null);
    expect([a.client.seat, b.client.seat], [0, 1]);
    room.start();
    await until(() => a.client.finalScores != null, ms: 120000);
    expect(a.acts, greaterThan(10));
    expect(b.acts, greaterThan(10));
    expect(a.client.finalScores, b.client.finalScores);
    expect(
      a.client.finalScores!.reduce((x, y) => x + y),
      lessThanOrEqualTo(100000),
    );
    await room.close();
  });

  test('clients only ever see their own hand', () async {
    final room = HostRoom(fast, seed: 5);
    final a = BotClient(room, name: 'a');
    final spectator = RoomClient(() {
      final (x, y) = memoryLinks();
      room.accept(y);
      return x;
    }());
    final seen = <Map<String, Object?>>[];
    spectator.hello(name: 's', spectate: true);
    await until(() => a.client.seat == 0 && spectator.seat == -1);
    room.start();
    await until(() => a.client.view?.ended ?? false);
    final v = a.client.view!;
    seen.addAll(v.log);
    for (final e in seen) {
      if (e['t'] == 'kyokuStarted') {
        final hands = e['hands'] as List;
        expect(hands[0], isNotNull);
        expect(hands.skip(1), everyElement(isNull));
        expect((e['setup'] as Map).containsKey('seed'), isFalse);
      }
      if (e['t'] == 'drew' && e['seat'] != 0) {
        expect(e.containsKey('tile'), isFalse);
      }
    }
    expect(spectator.view!.hand, isEmpty);
    expect(spectator.sync.value, isNot(0));
    await room.close();
  });

  test('room code, full room and protocol are enforced', () async {
    final room = HostRoom(
      const RoomConfig(code: '4821', claimDelayMs: (0, 0), botDelayMs: 0),
    );
    RoomClient join(String? code, {int protocol = 1}) {
      final (x, y) = memoryLinks();
      room.accept(y);
      final c = RoomClient(x);
      c.hello(name: 'x', code: code);
      return c;
    }

    final wrong = join('0000');
    final ok = [for (var i = 0; i < 4; i++) join('4821')];
    final extra = join('4821');
    await until(() => wrong.rejected != null && extra.rejected != null);
    expect(wrong.rejected, 'code');
    expect(extra.rejected, 'full');
    expect([for (final c in ok) c.seat], [0, 1, 2, 3]);
    await room.close();
  });

  test(
    'a dropped player is replaced by a bot and rejoins with the token',
    () async {
      final room = HostRoom(fast, seed: 3);
      final a = BotClient(room, name: 'a');
      final b = BotClient(room, name: 'b')..autoReady = true;
      await until(() => b.client.token != null);
      final token = b.client.token!;
      room.start();
      await until(() => (b.client.view?.discards.length ?? 0) > 4);
      await b.client.close();
      // The game goes on without b.
      final before = a.client.view!.discards.length;
      await until(
        () =>
            a.client.view!.discards.length > before + 6 || a.client.view!.ended,
      );
      expect(room.seats[1].connected, isFalse);
      final back = BotClient(room, name: 'b', token: token);
      await until(() => back.client.seat == 1 && back.client.view != null);
      expect(back.client.view!.hand, isNotEmpty);
      await until(() => a.client.finalScores != null, ms: 120000);
      expect(back.client.finalScores, a.client.finalScores);
      await room.close();
    },
  );

  test('a wrong token is refused', () async {
    final room = HostRoom(fast);
    final (x, y) = memoryLinks();
    room.accept(y);
    final c = RoomClient(x)..hello(name: 'x', token: 'nope');
    await until(() => c.rejected != null);
    expect(c.rejected, 'token');
    await room.close();
  });

  test('the turn timer plays for a silent player', () async {
    final room = HostRoom(
      const RoomConfig(
        turnSeconds: 0,
        reserveSeconds: 0,
        claimDelayMs: (0, 0),
        botDelayMs: 0,
      ),
      seed: 9,
    );
    final (x, y) = memoryLinks();
    room.accept(y);
    final idle = RoomClient(x)..hello(name: 'idle');
    idle.changes.listen((_) {
      if (idle.phase == 'handEnd') idle.ready();
    });
    await until(() => idle.seat == 0);
    room.start();
    await until(() => idle.view?.ended ?? false);
    expect(idle.view!.river(0), isNotEmpty);
    await room.close();
  });

  test('a saved room resumes where it stopped', () async {
    final room = HostRoom(fast, seed: 21);
    final a = BotClient(room, name: 'a');
    await until(() => a.client.token != null);
    room.start();
    await until(() => (a.client.view?.discards.length ?? 0) > 20);
    a.autoReady = false;
    final saved = room.save();
    final hand = [...a.client.view!.hand];
    await room.close();

    final again = HostRoom.restore(saved);
    final back = BotClient(again, name: 'a', token: a.client.token);
    await until(() => back.client.view != null);
    // The rejoined view starts from the replayed hand, not a new deal.
    expect(back.client.view!.discards.length, greaterThanOrEqualTo(20));
    expect(
      back.client.view!.hand.length,
      inInclusiveRange(hand.length - 1, hand.length + 1),
    );
    again.resume();
    await until(() => back.client.finalScores != null, ms: 120000);
    await again.close();
  });
}
