import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:jantaku_netplay/jantaku_netplay.dart';

import 'discovery.dart' show serviceType;
import 'web_bundle.dart';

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

/// The host's listener: WebSockets on `/ws` feed the [HostRoom]; any other
/// path serves the bundled web client, so a phone or laptop on the same
/// network can join from a browser. Announced over mDNS for native apps.
class HostServer {
  HostServer._(this._http, this._broadcast);

  static bool get supported => true;
  static const defaultPort = 47210;

  final HttpServer _http;
  final BonsoirBroadcast? _broadcast;

  int get port => _http.port;

  /// LAN IPv4 addresses to put in the QR code and on screen.
  List<String> addresses = const [];

  static Future<HostServer> start(HostRoom room, {String? name}) async {
    HttpServer http;
    try {
      http = await HttpServer.bind(InternetAddress.anyIPv4, defaultPort);
    } on SocketException {
      http = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    final web = await WebBundle.load();
    http.listen((req) async {
      if (req.uri.path == '/ws' && WebSocketTransformer.isUpgradeRequest(req)) {
        final ws = await WebSocketTransformer.upgrade(req);
        ws.pingInterval = const Duration(seconds: 5);
        room.accept(_SocketLink(ws));
        return;
      }
      await web.serve(req);
    });
    BonsoirBroadcast? broadcast;
    try {
      broadcast = BonsoirBroadcast(
        service: BonsoirService(
          name: name ?? 'Jantaku',
          type: serviceType,
          port: http.port,
          attributes: {
            'v': '$protocolVersion',
            if (room.config.code != null) 'code': '1',
          },
        ),
      );
      await broadcast.initialize();
      await broadcast.start();
    } on Object {
      // No mDNS (e.g. Linux without Avahi): joining by QR or address still works.
      broadcast = null;
    }
    final server = HostServer._(http, broadcast);
    server.addresses = await _lanAddresses();
    return server;
  }

  /// Where this device could host the room if the current host goes.
  static Future<Reach?> reach() async {
    final a = await _lanAddresses();
    return a.isEmpty ? null : (addresses: a, port: defaultPort);
  }

  static Future<List<String>> _lanAddresses() async {
    final out = <String>[];
    for (final i in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    )) {
      for (final a in i.addresses) {
        if (!a.isLoopback && !a.isLinkLocal) out.add(a.address);
      }
    }
    // Typical home networks first.
    out.sort(
      (a, b) =>
          (a.startsWith('192.168.') ? 0 : 1) -
          (b.startsWith('192.168.') ? 0 : 1),
    );
    return out;
  }

  Future<void> stop() async {
    await _broadcast?.stop();
    await _http.close(force: true);
  }
}
