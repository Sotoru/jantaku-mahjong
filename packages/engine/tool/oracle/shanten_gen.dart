// Random partial hands (1..14 tiles, never 3n) with our shanten, as JSONL
// for check_shanten.py.
import 'dart:convert';
import 'dart:io';

import 'package:jantaku_engine/jantaku_engine.dart';

void main(List<String> args) {
  final n = int.parse(args[0]);
  final rng = Rng(int.parse(args[1]));
  const sizes = [1, 2, 4, 5, 7, 8, 10, 11, 13, 14];
  for (var i = 0; i < n; i++) {
    final size = sizes[rng.nextInt(sizes.length)];
    // Narrow kind pools produce dense, hard shapes (many pairs, quads).
    final pool = 4 + rng.nextInt(31);
    final start = rng.nextInt(34 - pool + 1);
    final c = List.filled(34, 0);
    var placed = 0;
    while (placed < size) {
      final k = start + rng.nextInt(pool);
      if (c[k] < 4) {
        c[k]++;
        placed++;
      }
    }
    stdout.writeln(
      jsonEncode({'c': c, 's': shanten(c), 'r': regularShanten(c)}),
    );
  }
}
