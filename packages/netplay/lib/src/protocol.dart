import 'dart:convert';

import 'package:jantaku_engine/jantaku_engine.dart';

import 'host.dart' show Reach, reachToJson;

/// Every message is one JSON object with a `t` field. Client to host:
/// `hello`, `act`, `ready`, `chat`, `assist`. Host to client: `welcome`, `reject`,
/// `lobby`, `event`, `legal`, `timer`, `waiting`, `chat`, `gameOver`,
/// `resync`, `beat` (heartbeat) and, to successors only, `state`.
abstract final class Msg {
  static String encode(Map<String, Object?> m) => jsonEncode(m);

  static Map<String, Object?> decode(Object? raw) {
    if (raw is! String) throw const FormatException('binary frame');
    final m = jsonDecode(raw);
    if (m is! Map<String, Object?> || m['t'] is! String) {
      throw const FormatException('not a message');
    }
    return m;
  }

  /// First message from a client. [token] rejoins a seat after a drop.
  static Map<String, Object?> hello({
    required String name,
    String? code,
    String? token,
    bool spectate = false,
    Reach? reach,
  }) => {
    't': 'hello',
    'protocol': protocolVersion,
    'name': name,
    'code': ?code,
    'token': ?token,
    if (spectate) 'spectate': true,
    if (reach != null) 'reach': reachToJson(reach),
  };

  static Map<String, Object?> act(Command c) => {'t': 'act', 'cmd': c.toJson()};
}

/// Why the host refused a `hello`.
enum RejectReason { protocol, code, full, token }

/// Running hash of the event stream a client received, so host and client
/// can tell they saw the same thing (FNV-1a over the JSON).
class SyncHash {
  int value = 0x811c9dc5;

  void add(Map<String, Object?> event) {
    for (final b in utf8.encode(jsonEncode(event))) {
      value = ((value ^ b) * 0x01000193) & 0xffffffff;
    }
  }
}
