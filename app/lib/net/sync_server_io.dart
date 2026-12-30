import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';

import '../data/sync.dart' show syncPort;
import 'host_server.dart';
import 'sync_server.dart' show syncServiceType;

class _SocketLink implements Link {
  _SocketLink(this._ws)
    : incoming = _ws.where((m) => m is String).cast<String>();

  final WebSocket _ws;

  @override
  final Stream<String> incoming;

  @override
  void send(String message) {
    if (_ws.readyState == WebSocket.open) _ws.add(message);
  }

  @override
  Future<void> close() => _ws.close();
}

/// Waits for another device to sync with: WebSockets on `/sync`, announced
/// over mDNS so the other app finds it without typing an address.
class SyncServer {
  SyncServer._(this._http, this._broadcast, this.addresses);

  static bool get supported => true;

  final HttpServer _http;
  final BonsoirBroadcast? _broadcast;
  final List<String> addresses;
  final _links = StreamController<Link>();

  int get port => _http.port;

  /// The next device that connects.
  late final Future<Link> next = _links.stream.first;

  static Future<SyncServer> start({String? name}) async {
    HttpServer http;
    try {
      http = await HttpServer.bind(InternetAddress.anyIPv4, syncPort);
    } on SocketException {
      http = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    BonsoirBroadcast? broadcast;
    try {
      broadcast = BonsoirBroadcast(
        service: BonsoirService(
          name: name ?? 'Jantaku',
          type: syncServiceType,
          port: http.port,
        ),
      );
      await broadcast.initialize();
      await broadcast.start();
    } on Object {
      broadcast = null;
    }
    final reach = await HostServer.reach();
    final s = SyncServer._(http, broadcast, reach?.addresses ?? const []);
    http.listen((req) async {
      if (req.uri.path == '/sync' &&
          WebSocketTransformer.isUpgradeRequest(req)) {
        final ws = await WebSocketTransformer.upgrade(req);
        if (s._links.isClosed) {
          await ws.close();
          return;
        }
        s._links.add(_SocketLink(ws));
        await s._links.close();
        return;
      }
      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
    });
    return s;
  }

  Future<void> stop() async {
    if (!_links.isClosed) await _links.close();
    await _broadcast?.stop();
    await _http.close(force: true);
  }
}
