import 'package:jantaku_netplay/jantaku_netplay.dart';

/// A browser cannot listen: it syncs by connecting to a native device.
class SyncServer {
  static bool get supported => false;

  static Future<SyncServer> start({String? name}) =>
      throw UnsupportedError('waiting for a sync needs the native app');

  List<String> get addresses => const [];
  int get port => 0;
  Future<Link> get next => throw UnsupportedError('no sync server');
  Future<void> stop() async {}
}
