import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_mahjong/data/store.dart';
import 'package:jantaku_mahjong/game/controller.dart';
import 'package:jantaku_mahjong/net/host_server.dart';
import 'package:jantaku_mahjong/settings.dart';

Future<void> until(bool Function() done, {int seconds = 60}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!done()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('until');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

/// Two real app controllers on this machine: one hosts on the real
/// WebSocket server, the other joins. The host quits mid-game; the guest,
/// first in line, reopens the room from its copy and plays on as host.
void main() {
  test(
    'a guest takes over the room when the host quits',
    () async {
      ProviderContainer controller() {
        final c = ProviderContainer();
        c
            .read(settingsProvider.notifier)
            .update((s) => s.copyWith(speed: BotSpeed.fast));
        return c;
      }

      final mac = controller();
      final phone = controller();
      addTearDown(mac.dispose);
      addTearDown(phone.dispose);
      await mac.read(gameProvider.notifier).host(name: 'Mac');
      final port = mac.read(gameProvider.notifier).server!.port;
      final guest = phone.read(gameProvider.notifier);
      await guest.join(
        Uri(scheme: 'ws', host: '127.0.0.1', port: port, path: '/ws'),
        name: 'Phone',
      );
      await until(() => phone.read(gameProvider)?.seat == 1);
      mac.read(gameProvider.notifier).start();
      // The phone's own moves come from a bot so the hand keeps going.
      final bot = HeuristicBot(BotLevel.advanced, seed: 2);
      phone.listen(gameProvider, (_, s) {
        if (s == null) return;
        if (s.phase == Phase.handEnd) guest.next();
        if (s.view != null && s.legal.isNotEmpty) {
          final cmd = bot.decide(s.view!, s.legal);
          scheduleMicrotask(() => guest.act(cmd));
        }
      });
      final hostBot = HeuristicBot(BotLevel.advanced, seed: 1);
      mac.listen(gameProvider, (_, s) {
        if (s == null) return;
        final host = mac.read(gameProvider.notifier);
        if (s.phase == Phase.handEnd) host.next();
        if (s.view != null && s.legal.isNotEmpty) {
          final cmd = hostBot.decide(s.view!, s.legal);
          scheduleMicrotask(() => host.act(cmd));
        }
      });
      await until(
        () => (phone.read(gameProvider)?.view?.discards.length ?? 0) > 6,
      );
      final seen = phone.read(gameProvider)!.view!.log.length;

      // The host frees its port first, so the guest can listen on it.
      mac.read(gameProvider.notifier).quit();
      await until(
        () => guest.role == Role.host && guest.server != null,
        seconds: 30,
      );
      await until(() => (phone.read(gameProvider)?.view?.log.length ?? 0) > 0);
      final snap = phone.read(gameProvider)!;
      expect(snap.seat, 1);
      expect(snap.view!.log.length, greaterThanOrEqualTo(seen - 4));
      expect(snap.migrating, isFalse);
      // Play goes on at the new host: bots take the old host's seat.
      await until(
        () => phone.read(gameProvider)!.view!.log.length > seen + 8,
        seconds: 60,
      );
      // The phone kept one history entry for the whole game, migration or
      // not, with its own seat.
      final store = phone.read(storeProvider);
      final end = DateTime.now().add(const Duration(seconds: 90));
      var hands = <HandRow>[];
      while (hands.isEmpty && DateTime.now().isBefore(end)) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        final g = await store.games();
        if (g.isNotEmpty) hands = await store.handsOf(g.single.uid);
      }
      final games = await store.games();
      expect(games, hasLength(1));
      expect(games.single.seat, 1);
      expect(hands, isNotEmpty);
      guest.quit();
    },
    skip: !HostServer.supported,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
