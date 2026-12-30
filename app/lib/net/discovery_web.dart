import 'discovery.dart';

/// No mDNS in browsers: the web client joins by address or QR link.
Stream<List<FoundRoom>> discoverRooms() => Stream.value(const []);
