import 'package:jantaku_netplay/jantaku_netplay.dart';

/// Browsers cannot listen for connections: the web app is client-only.
class HostServer {
  static bool get supported => false;
  static const defaultPort = 47210;

  static Future<HostServer> start(HostRoom room, {String? name}) =>
      throw UnsupportedError('hosting needs the native app');

  /// A browser cannot take over a room.
  static Future<Reach?> reach() async => null;

  int get port => 0;
  List<String> get addresses => const [];
  Future<void> stop() async {}
}
