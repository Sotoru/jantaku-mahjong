import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_mahjong/net/ws_link.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';

/// A real WebSocket host on localhost with two remote clients played by
/// bots: the same path the Mac and the Android phone take on a LAN.
void main() {
  test('two clients play a full game over real WebSockets', () async {
    final room = HostRoom(
      const RoomConfig(code: '1234', claimDelayMs: (0, 20), botDelayMs: 0),
      seed: 4,
    );
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    http.listen((req) async {
      final ws = await WebSocketTransformer.upgrade(req);
      room.accept(_Link(ws));
    });
    final uri = Uri(
      scheme: 'ws',
      host: '127.0.0.1',
      port: http.port,
      path: '/ws',
    );
    final clients = <RoomClient>[];
    for (final name in ['Mac', 'Android']) {
      final c = RoomClient(await WsLink.connect(uri));
      final bot = HeuristicBot(BotLevel.advanced, seed: name.length);
      c.changes.listen((_) {
        if (c.phase == 'handEnd' || (c.view?.ended ?? false)) c.ready();
        if (c.view != null && c.legal.isNotEmpty) {
          c.act(bot.decide(c.view!, c.legal));
        }
      });
      c.hello(name: name, code: '1234');
      clients.add(c);
    }
    final end = DateTime.now().add(const Duration(seconds: 120));
    while (clients.any((c) => c.seat == null)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(room.seats.map((s) => s.name).take(2), ['Mac', 'Android']);
    room.start();
    while (clients.any((c) => c.finalScores == null)) {
      if (DateTime.now().isAfter(end)) fail('game did not finish');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(clients[0].finalScores, clients[1].finalScores);
    await room.close();
    await http.close(force: true);
  }, timeout: const Timeout(Duration(minutes: 3)));
}

class _Link implements Link {
  _Link(this._ws) : incoming = _ws.where((m) => m is String).cast<String>();
  final WebSocket _ws;
  @override
  final Stream<String> incoming;
  @override
  void send(String m) {
    if (_ws.readyState == WebSocket.open) _ws.add(m);
  }

  @override
  Future<void> close() => _ws.close();
}
