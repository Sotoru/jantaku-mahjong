// Headless LAN host for testing: `dart run tool/serve.dart [web.zip] [code]`.
// Serves the zipped web client and runs a room on port 47210; type `s` and
// Enter to deal once players have joined.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';

Future<void> main(List<String> args) async {
  final files = <String, List<int>>{};
  if (args.isNotEmpty) {
    for (final f
        in ZipDecoder().decodeBytes(File(args[0]).readAsBytesSync()).files) {
      if (f.isFile) files[f.name] = f.content as List<int>;
    }
  }
  final code = args.length > 1 && args[1] != '-' ? args[1] : null;
  final turn = args.length > 2 ? int.parse(args[2]) : null;
  final room = HostRoom(
    RoomConfig(code: code, turnSeconds: turn, botDelayMs: 300),
  );
  final http = await HttpServer.bind(InternetAddress.anyIPv4, 47210);
  http.listen((req) async {
    if (req.uri.path == '/ws' && WebSocketTransformer.isUpgradeRequest(req)) {
      final ws = await WebSocketTransformer.upgrade(req);
      room.accept(_Link(ws));
      return;
    }
    var path = req.uri.path.replaceFirst(RegExp('^/+'), '');
    if (!files.containsKey(path)) path = 'index.html';
    final body = files[path];
    if (body == null) {
      req.response.statusCode = 404;
    } else {
      final ext = path.split('.').last;
      req.response.headers.contentType = ContentType.parse(
        {
              'html': 'text/html',
              'js': 'text/javascript',
              'mjs': 'text/javascript',
              'wasm': 'application/wasm',
              'json': 'application/json',
            }[ext] ??
            'application/octet-stream',
      );
      req.response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      req.response.add(body);
    }
    await req.response.close();
  });
  room.changes.listen(
    (_) => print(
      'seats ${[for (final s in room.seats) '${s.name}:${s.human}/${s.connected}']} phase ${room.phase}',
    ),
  );
  print('listening on :47210');
  await for (final line
      in stdin.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.trim() == 's') room.start();
    if (line.trim() == 'q') break;
  }
  await room.close();
  await http.close(force: true);
}

class _Link implements Link {
  _Link(this._ws) : incoming = _ws.where((m) => m is String).cast<String>();
  final WebSocket _ws;
  @override
  final Stream<String> incoming;
  @override
  void send(String m) => _ws.add(m);
  @override
  Future<void> close() => _ws.close();
}
