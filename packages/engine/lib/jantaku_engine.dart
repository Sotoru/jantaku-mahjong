/// Riichi mahjong engine: pure Dart, no Flutter, JSON in and out.
library;

export 'src/commands.dart';
export 'src/events.dart';
export 'src/game.dart';
export 'src/kyoku.dart';
export 'src/meld.dart';
export 'src/rng.dart';
export 'src/rules.dart';
export 'src/scoring.dart';
export 'src/shape.dart';
export 'src/shanten.dart';
export 'src/table_view.dart';
export 'src/tile.dart';

/// Wire protocol version; bump on any breaking change to commands/events.
const protocolVersion = 1;
