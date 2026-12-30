import 'dart:convert';

import 'tile.dart';

/// Something a player asks the engine to do. Validated against `Kyoku.legal`.
sealed class Command {
  const Command(this.seat);

  final int seat;

  String get type;
  Map<String, Object?> get _fields => const {};

  Map<String, Object?> toJson() => {'t': type, 'seat': seat, ..._fields};

  static Command fromJson(Map<String, Object?> j) {
    final seat = j['seat'] as int;
    List<Tile> pair() => [for (final id in j['tiles'] as List) Tile(id as int)];
    return switch (j['t']) {
      'discard' => Discard(
        seat,
        Tile(j['tile'] as int),
        riichi: j['riichi'] == true,
      ),
      'tsumo' => Tsumo(seat),
      'kan' => Kan(seat, j['kind'] as int),
      'ron' => Ron(seat),
      'pon' => Pon(seat, pair()),
      'chi' => Chi(seat, pair()),
      'daiminkan' => Daiminkan(seat),
      'pass' => Pass(seat),
      final t => throw FormatException('unknown command $t'),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is Command && jsonEncode(other.toJson()) == jsonEncode(toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;

  @override
  String toString() => jsonEncode(toJson());
}

class Discard extends Command {
  const Discard(super.seat, this.tile, {this.riichi = false});
  final Tile tile;
  final bool riichi;
  @override
  String get type => 'discard';
  @override
  Map<String, Object?> get _fields => {
    'tile': tile.id,
    if (riichi) 'riichi': true,
  };
}

class Tsumo extends Command {
  const Tsumo(super.seat);
  @override
  String get type => 'tsumo';
}

/// Ankan or shouminkan of [kind] during the player's own turn.
class Kan extends Command {
  const Kan(super.seat, this.kind);
  final int kind;
  @override
  String get type => 'kan';
  @override
  Map<String, Object?> get _fields => {'kind': kind};
}

class Ron extends Command {
  const Ron(super.seat);
  @override
  String get type => 'ron';
}

class Pon extends Command {
  Pon(super.seat, List<Tile> tiles) : tiles = _sorted(tiles);
  final List<Tile> tiles;
  @override
  String get type => 'pon';
  @override
  Map<String, Object?> get _fields => {
    'tiles': [for (final t in tiles) t.id],
  };
}

class Chi extends Command {
  Chi(super.seat, List<Tile> tiles) : tiles = _sorted(tiles);
  final List<Tile> tiles;
  @override
  String get type => 'chi';
  @override
  Map<String, Object?> get _fields => {
    'tiles': [for (final t in tiles) t.id],
  };
}

class Daiminkan extends Command {
  const Daiminkan(super.seat);
  @override
  String get type => 'daiminkan';
}

class Pass extends Command {
  const Pass(super.seat);
  @override
  String get type => 'pass';
}

List<Tile> _sorted(List<Tile> t) => [...t]..sort((a, b) => a.id - b.id);
