import 'package:jantaku_engine/jantaku_engine.dart';

/// Builds a full [Kyoku] that matches everything [v] has seen, with the
/// hidden part (opponents' hands and draws, the rest of the wall) sampled at
/// random. Riichi opponents get a tenpai hand without furiten.
///
/// Works by walking the event log and tracking, per opponent, which wall
/// positions are still unknown tiles in their hand: a tile they show
/// (discard, meld) is pinned to one of those positions when it appears.
/// Returns null when a sample cannot be made consistent (rare, e.g. a
/// riichi hand that cannot be completed); callers retry or skip.
World? sampleWorld(TableView v, Rng rng) {
  final log = v.log;
  if (log.isEmpty || log.first['t'] != 'kyokuStarted') return null;
  final setupJson = log.first['setup'] as Map<String, Object?>;
  final dealer = setupJson['dealer'] as int;
  final wall = List<int?>.filled(136, null);
  final used = <int>{};
  void pin(int pos, int id) {
    wall[pos] = id;
    used.add(id);
  }

  final open = List.generate(4, (_) => <int>[]); // unknown positions in hand
  final lastDraw = List<int?>.filled(4, null);
  final mine = (log.first['hands'] as List)[v.seat] as List;
  for (var i = 0; i < 4; i++) {
    final s = (dealer + i) % 4;
    for (var j = 0; j < 13; j++) {
      final pos = 13 * i + j;
      if (s == v.seat) {
        pin(pos, mine[j] as int);
      } else {
        open[s].add(pos);
      }
    }
  }
  var live = 52, rinshan = 0, dora = 0;
  pin(131, log.first['dora'] as int);
  final commands = <Command>[];

  int take(int s, {int? avoid}) {
    final i = open[s].lastIndexWhere((p) => p != avoid);
    if (i < 0) throw StateError('inconsistent');
    return open[s].removeAt(i);
  }

  try {
    for (final e in log.skip(1)) {
      switch (e['t']) {
        case 'drew':
          final s = e['seat'] as int;
          final pos = e['rinshan'] == true ? 135 - rinshan++ : live++;
          lastDraw[s] = pos;
          if (s == v.seat) {
            pin(pos, e['tile'] as int);
          } else {
            open[s].add(pos);
          }
        case 'discarded':
          final s = e['seat'] as int;
          final id = e['tile'] as int;
          if (s != v.seat) {
            final pos = e['tsumogiri'] == true
                ? lastDraw[s]!
                : take(s, avoid: lastDraw[s]);
            if (e['tsumogiri'] == true) open[s].remove(pos);
            pin(pos, id);
          }
          lastDraw[s] = null;
          commands.add(Discard(s, Tile(id), riichi: e['riichi'] == true));
        case 'called':
          final s = e['seat'] as int;
          final m = Meld.fromJson(e['meld'] as Map<String, Object?>);
          final fromHand = switch (m.type) {
            MeldType.shouminkan => [
              m.tiles.firstWhere(
                (t) =>
                    !v.melds[s].any((x) => x.tiles.contains(t)) ||
                    _added(log, e, t),
              ),
            ],
            _ => [
              for (final t in m.tiles)
                if (t != m.called) t,
            ],
          };
          if (s != v.seat) {
            for (final t in fromHand) {
              pin(take(s), t.id);
            }
          }
          lastDraw[s] = null;
          commands.add(switch (m.type) {
            MeldType.chi => Chi(s, fromHand),
            MeldType.pon => Pon(s, fromHand),
            MeldType.daiminkan => Daiminkan(s),
            _ => Kan(s, m.kind),
          });
        case 'doraRevealed':
          pin(131 - 2 * ++dora, e['indicator'] as int);
      }
    }
  } on StateError {
    return null;
  }

  // Hidden hands: a tenpai, non-furiten hand for riichi seats, else random.
  final pool = [
    for (var i = 0; i < 136; i++)
      if (!used.contains(i)) i,
  ];
  rng.shuffle(pool);
  for (var s = 0; s < 4; s++) {
    if (s == v.seat || open[s].isEmpty) continue;
    final n = open[s].length;
    List<int>? hand;
    if (v.isRiichi(s)) {
      final river = {for (final d in v.river(s)) d.tile.kind};
      for (var tries = 0; tries < 60 && hand == null; tries++) {
        final h = _tenpaiFrom(pool, n, rng);
        if (h == null) continue;
        final waits = waitKinds(kindCounts(h.map(Tile.new)));
        if (waits.isNotEmpty && !waits.any(river.contains)) hand = h;
      }
      if (hand == null) return null;
    } else {
      hand = pool.take(n).toList();
    }
    for (final id in hand) {
      pool.remove(id);
    }
    for (final (i, pos) in open[s].indexed) {
      wall[pos] = hand[i];
    }
  }
  var next = 0;
  for (var i = 0; i < 136; i++) {
    wall[i] ??= pool[next++];
  }

  final world = World(
    KyokuSetup(
      seed: 0,
      dealer: dealer,
      roundWind: setupJson['roundWind'] as int,
      honba: setupJson['honba'] as int,
      riichiSticks: setupJson['riichiSticks'] as int,
      scores: [for (final x in setupJson['scores'] as List) x as int],
      rules: Rules.fromJson(setupJson['rules'] as Map<String, Object?>),
      wall: [for (final id in wall) id!],
    ),
    commands,
  );
  final k = world.build();
  return k == null || k.ended || k.turn != v.seat ? null : world;
}

/// A sampled hand: setup with a full wall plus the commands so far.
class World {
  World(this.setup, this.commands);

  final KyokuSetup setup;
  final List<Command> commands;

  /// Replays to the present; null if a sampled hand made a command illegal.
  Kyoku? build() {
    final k = Kyoku(setup);
    try {
      for (final c in commands) {
        // A claim the real table answered with a call stays open for that
        // call; every other pending claim was passed.
        passExcept(k, c is Discard || c is Kan ? -1 : c.seat);
        k.apply(c);
      }
      passExcept(k, -1);
    } on ArgumentError {
      return null;
    }
    return k;
  }
}

/// Every seat with a pending claim except [seat] passes.
void passExcept(Kyoku k, int seat) {
  for (final s in k.pendingSeats) {
    if (s != seat && k.legal(s).contains(Pass(s))) k.apply(Pass(s));
  }
}

bool _added(List<Map<String, Object?>> log, Map<String, Object?> e, Tile t) {
  // The tile added to a pon is the one not in the earlier pon meld.
  final s = e['seat'] as int;
  final kind = (Meld.fromJson(e['meld'] as Map<String, Object?>)).kind;
  for (final x in log) {
    if (identical(x, e)) break;
    if (x['t'] == 'called' && x['seat'] == s) {
      final m = Meld.fromJson(x['meld'] as Map<String, Object?>);
      if (m.type == MeldType.pon && m.kind == kind) return !m.tiles.contains(t);
    }
  }
  return false;
}

/// [n] ids (3k+1) from [pool] that form a tenpai hand: k random sets and a
/// pair, minus one tile.
List<int>? _tenpaiFrom(List<int> pool, int n, Rng rng) {
  final byKind = List.generate(34, (_) => <int>[]);
  for (final id in pool) {
    byKind[id ~/ 4].add(id);
  }
  final out = <int>[];
  bool takeKinds(List<int> kinds) {
    final need = <int, int>{};
    for (final k in kinds) {
      need[k] = (need[k] ?? 0) + 1;
    }
    if (need.entries.any((x) => byKind[x.key].length < x.value)) return false;
    for (final k in kinds) {
      out.add(byKind[k].removeLast());
    }
    return true;
  }

  var ok = false;
  for (var t = 0; t < 30 && !ok; t++) {
    final k = rng.nextInt(34);
    ok = takeKinds([k, k]);
  }
  if (!ok) return null;
  for (var s = 0; s < n ~/ 3; s++) {
    ok = false;
    for (var t = 0; t < 30 && !ok; t++) {
      final k = rng.nextInt(34);
      ok = rng.nextInt(4) > 0 && k < 27 && k % 9 <= 6
          ? takeKinds([k, k + 1, k + 2])
          : takeKinds([k, k, k]);
    }
    if (!ok) return null;
  }
  out.removeAt(rng.nextInt(out.length));
  return out;
}
