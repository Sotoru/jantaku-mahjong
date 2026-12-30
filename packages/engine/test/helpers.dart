import 'package:jantaku_engine/jantaku_engine.dart';

/// Builds a wall: 13-tile hands for seats 0..3 (dealer 0), then the live
/// draws in order, then the rest of the tiles. Dead wall gets the leftovers.
List<int> stackedWall(List<String> hands, String draws, {String dead = ''}) {
  final used = <int>{};
  final dealt = [for (final h in hands) parseTiles(h, used)];
  for (final h in dealt) {
    if (h.length != 13) throw ArgumentError('hand needs 13 tiles: $h');
  }
  final live = parseTiles(draws, used);
  final deadTiles = parseTiles(dead, used);
  final rest = [
    for (var i = 0; i < 136; i++)
      if (!used.contains(i)) i,
  ];
  final wall = [
    for (final h in dealt) ...h.map((t) => t.id),
    ...live.map((t) => t.id),
  ];
  final fill = 122 - wall.length;
  wall.addAll(rest.take(fill));
  // Dead wall, read from 135 down: rinshan tiles first, then indicators.
  final deadIds = [...deadTiles.map((t) => t.id), ...rest.skip(fill)];
  wall.addAll(deadIds.take(14).toList().reversed);
  return wall;
}

Kyoku stacked(
  List<String> hands,
  String draws, {
  String dead = '',
  Rules rules = const Rules(),
}) => Kyoku(
  KyokuSetup(
    seed: 0,
    rules: rules,
    wall: stackedWall(hands, draws, dead: dead),
  ),
);

Tile tile(Kyoku k, int seat, String name) =>
    k.hands[seat].firstWhere((t) => t.name == name);

/// Everyone who may claim passes.
void passAll(Kyoku k) {
  for (final s in k.pendingSeats) {
    if (k.legal(s).contains(Pass(s))) k.apply(Pass(s));
  }
}
