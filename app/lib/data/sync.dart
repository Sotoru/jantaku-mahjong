import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:jantaku_netplay/jantaku_netplay.dart';

import 'store.dart';

/// Port of the sync listener, next to the game's.
const syncPort = 47211;

/// A fresh 6-digit code for the device that waits.
String syncCode() => '${Random.secure().nextInt(900000) + 100000}';

/// Exchanges everything both devices hold over [link], then merges it into
/// [store]. The waiting side passes [expect] (the code it shows), the other
/// [code] (the one typed). Each side decides for itself with [samePlayer]
/// whether the other device is the same person (progress merged, games
/// become theirs) or someone else (their games kept under their name).
/// Returns how many games were new here.
Future<int> syncOver(
  Link link,
  Store store, {
  required bool samePlayer,
  String? code,
  String? expect,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final done = Completer<int>();
  var sent = false;
  Future<void> sendData() async {
    if (sent) return;
    sent = true;
    link.send(jsonEncode({'t': 'data', 'data': await store.exportAll()}));
  }

  void fail(Object e) {
    if (!done.isCompleted) done.completeError(e);
  }

  late final StreamSubscription<String> sub;
  sub = link.incoming.listen(
    (raw) async {
      try {
        final m = jsonDecode(raw) as Map<String, Object?>;
        switch (m['t']) {
          case 'hello' when expect != null:
            if (m['code'] != expect) {
              link.send(jsonEncode({'t': 'wrongCode'}));
              fail(const SyncError(SyncFailure.wrongCode));
              return;
            }
            await sendData();
          case 'wrongCode':
            fail(const SyncError(SyncFailure.wrongCode));
          case 'data':
            await sendData();
            final added = await store.importAll(
              m['data'] as Map<String, Object?>,
              samePlayer: samePlayer,
            );
            link.send(jsonEncode({'t': 'done'}));
            if (!done.isCompleted) done.complete(added);
          case 'done':
        }
      } on FormatException catch (e) {
        fail(SyncError(SyncFailure.badData, e.message));
      }
    },
    onDone: () => fail(const SyncError(SyncFailure.lost)),
    onError: (Object _) => fail(const SyncError(SyncFailure.lost)),
  );
  if (expect == null) link.send(jsonEncode({'t': 'hello', 'code': code}));
  try {
    return await done.future.timeout(
      timeout,
      onTimeout: () => throw const SyncError(SyncFailure.lost),
    );
  } finally {
    // Let the last message out before closing.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await sub.cancel();
    await link.close();
  }
}

enum SyncFailure { wrongCode, lost, badData }

class SyncError implements Exception {
  const SyncError(this.failure, [this.detail]);

  final SyncFailure failure;
  final String? detail;

  @override
  String toString() =>
      'SyncError(${failure.name}${detail == null ? '' : ': $detail'})';
}
