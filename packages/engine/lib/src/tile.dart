/// A physical tile, 0..135. Four copies per kind; `kind = id ~/ 4`.
///
/// Kinds 0..33: 1-9 man, 1-9 pin, 1-9 sou, then East South West North,
/// then Haku Hatsu Chun.
extension type const Tile(int id) {
  int get kind => id ~/ 4;

  /// Copy 0 of each suited five is the red one; only counts with `Rules.akaDora`.
  bool get isRed => id == 16 || id == 52 || id == 88;

  String get name => isRed ? '0${'mps'[kind ~/ 9]}' : kindName(kind);
}

String kindName(int kind) => '${kind % 9 + 1}${'mpsz'[kind ~/ 9]}';

bool isTerminalOrHonor(int kind) =>
    kind >= 27 || kind % 9 == 0 || kind % 9 == 8;

/// Parses compact notation (`123m0p77z`, `0` = red five) into distinct tiles.
List<Tile> parseTiles(String s, [Set<int>? usedIds]) {
  final used = usedIds ?? <int>{};
  final out = <Tile>[];
  final digits = <int>[];
  for (final ch in s.split('')) {
    final suit = 'mpsz'.indexOf(ch);
    if (suit < 0) {
      digits.add(int.parse(ch));
      continue;
    }
    for (final d in digits) {
      final red = d == 0;
      final kind = suit * 9 + (red ? 4 : d - 1);
      if (red && suit == 3) throw FormatException('no red honor: $s');
      final five = kind < 27 && kind % 9 == 4;
      final copies = red ? [0] : (five ? [1, 2, 3, 0] : [0, 1, 2, 3]);
      final copy = copies.firstWhere(
        (c) => !used.contains(kind * 4 + c),
        orElse: () => throw FormatException('too many ${kindName(kind)}: $s'),
      );
      used.add(kind * 4 + copy);
      out.add(Tile(kind * 4 + copy));
    }
    digits.clear();
  }
  if (digits.isNotEmpty) throw FormatException('missing suit: $s');
  return out;
}
