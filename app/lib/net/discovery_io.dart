import 'dart:async';

import 'package:bonsoir/bonsoir.dart';

import 'discovery.dart';

/// Rooms announced on the LAN, updated as they appear and go.
/// Same for sync partners with [type] `syncServiceType` (path `/sync`).
Stream<List<FoundRoom>> discoverRooms({
  String type = serviceType,
  String path = '/ws',
}) {
  late final StreamController<List<FoundRoom>> out;
  BonsoirDiscovery? d;
  final rooms = <String, FoundRoom>{};
  out = StreamController(
    onListen: () async {
      try {
        d = BonsoirDiscovery(type: type);
        await d!.initialize();
        d!.eventStream!.listen((e) {
          switch (e) {
            case BonsoirDiscoveryServiceFoundEvent(:final service):
              service.resolve(d!.serviceResolver);
            case BonsoirDiscoveryServiceResolvedEvent(:final service):
              final host =
                  service.hostAddresses
                      .where((a) => !a.contains(':'))
                      .firstOrNull ??
                  service.hostAddresses.firstOrNull ??
                  service.hostname;
              if (host == null) return;
              rooms[service.name] = FoundRoom(
                service.name,
                Uri(scheme: 'ws', host: host, port: service.port, path: path),
                needsCode: service.attributes['code'] == '1',
              );
              out.add(rooms.values.toList());
            case BonsoirDiscoveryServiceLostEvent(:final service):
              rooms.remove(service.name);
              out.add(rooms.values.toList());
            default:
          }
        });
        await d!.start();
      } on Object {
        out.add(const []);
      }
    },
    onCancel: () async => d?.stop(),
  );
  return out.stream;
}
