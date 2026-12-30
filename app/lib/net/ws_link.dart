import 'dart:async';

import 'package:jantaku_netplay/jantaku_netplay.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// A client's WebSocket to a host; works on native and on the web.
class WsLink implements Link {
  WsLink._(this._ch)
    : incoming = _ch.stream
          .where((m) => m is String)
          .cast<String>()
          .asBroadcastStream();

  final WebSocketChannel _ch;

  static Future<WsLink> connect(Uri uri) async {
    final ch = WebSocketChannel.connect(uri);
    await ch.ready.timeout(const Duration(seconds: 6));
    return WsLink._(ch);
  }

  @override
  final Stream<String> incoming;

  @override
  void send(String message) => _ch.sink.add(message);

  @override
  Future<void> close() async => _ch.sink.close();
}
