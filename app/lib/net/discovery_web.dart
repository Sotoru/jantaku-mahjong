import 'discovery.dart';

/// No mDNS in browsers: the web client joins by address or QR link.
Stream<List<FoundRoom>> discoverRooms({
  String type = serviceType,
  String path = '/ws',
}) => Stream.value(const []);
