import 'dart:async';

import 'client.dart';
import 'host.dart';
import 'link.dart';

/// Opens a link to the room that took over at [reach]; throws if nobody
/// answers there.
typedef Dial = Future<Link> Function(Reach reach);

/// Reopens the room on this device from its copy [state]; returns a link
/// into it for this player.
typedef TakeOver = Future<Link> Function(Map<String, Object?> state);

/// Run by a player whose host went away mid-game. Walks the successors in
/// order: the first one that is this device takes over from its copy of the
/// room (so a successor whose predecessors don't answer hosts itself);
/// everyone else connects to the first one that answers. Returns the link
/// to rejoin over, or null if the room is gone.
Future<Link?> failover(
  RoomClient lost, {
  required Dial dial,
  TakeOver? takeOver,
  Duration patience = const Duration(seconds: 6),
}) async {
  if (lost.phase == 'lobby' || lost.phase == 'over') return null;
  for (final s in lost.successors) {
    if (s.seat == lost.seat) {
      final state = lost.hostState;
      if (takeOver == null || state == null) continue;
      return takeOver(state);
    }
    // The successor needs a moment to reopen the room.
    final end = DateTime.now().add(patience);
    while (true) {
      try {
        return await dial(s.reach);
      } on Object {
        if (DateTime.now().isAfter(end)) break;
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
  }
  return null;
}

/// Says hello again on [link] as the same player [lost] was.
RoomClient rejoin(
  RoomClient lost,
  Link link, {
  required String name,
  Reach? reach,
  Duration? silence,
}) => RoomClient(link, silence: silence)
  ..hello(
    name: name,
    token: lost.seat == -1 ? null : lost.token,
    spectate: lost.seat == -1,
    reach: reach,
  );
