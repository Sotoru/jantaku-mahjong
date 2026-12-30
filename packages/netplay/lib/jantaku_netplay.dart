/// LAN play: room host, client and wire protocol. Pure Dart; transports
/// (WebSocket server, mDNS) live in the app.
library;

export 'package:jantaku_engine/jantaku_engine.dart' show protocolVersion;

export 'src/client.dart';
export 'src/failover.dart';
export 'src/host.dart';
export 'src/link.dart';
export 'src/protocol.dart';
