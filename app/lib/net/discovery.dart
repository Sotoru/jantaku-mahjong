export 'discovery_io.dart' if (dart.library.js_interop) 'discovery_web.dart';

const serviceType = '_jantaku._tcp';

class FoundRoom {
  const FoundRoom(this.name, this.uri, {required this.needsCode});

  final String name;
  final Uri uri;
  final bool needsCode;
}
