import 'tile.dart';

enum MeldType { chi, pon, daiminkan, shouminkan, ankan }

class Meld {
  const Meld(this.type, this.tiles, {this.called, this.from});

  final MeldType type;

  /// All tiles of the meld, including the called one.
  final List<Tile> tiles;
  final Tile? called;

  /// Seat the called tile came from; null for ankan.
  final int? from;

  bool get isKan =>
      type == MeldType.daiminkan ||
      type == MeldType.shouminkan ||
      type == MeldType.ankan;
  bool get isOpen => type != MeldType.ankan;
  int get kind => tiles.map((t) => t.kind).reduce((a, b) => a < b ? a : b);

  Map<String, Object?> toJson() => {
    'type': type.name,
    'tiles': [for (final t in tiles) t.id],
    if (called != null) 'called': called!.id,
    if (from != null) 'from': from,
  };

  factory Meld.fromJson(Map<String, Object?> j) => Meld(
    MeldType.values.byName(j['type'] as String),
    tilesFromJson(j['tiles']),
    called: j['called'] == null ? null : Tile(j['called'] as int),
    from: j['from'] as int?,
  );
}

List<Tile> tilesFromJson(Object? j) => [
  for (final id in j as List) Tile(id as int),
];
