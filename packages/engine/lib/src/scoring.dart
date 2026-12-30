import 'events.dart';
import 'meld.dart';
import 'shape.dart';
import 'tile.dart';

/// Every yaku the engine knows, with closed/open han; yakuman use 13 per level.
enum Yaku {
  riichi('Riichi', '立直', 1, 0),
  doubleRiichi('Double Riichi', '両立直', 2, 0),
  ippatsu('Ippatsu', '一発', 1, 0),
  menzenTsumo('Menzen Tsumo', '門前清自摸和', 1, 0),
  pinfu('Pinfu', '平和', 1, 0),
  tanyao('Tanyao', '断幺九', 1, 1),
  iipeikou('Iipeikou', '一盃口', 1, 0),
  hakuYakuhai('Yakuhai: Haku', '役牌 白', 1, 1),
  hatsuYakuhai('Yakuhai: Hatsu', '役牌 發', 1, 1),
  chunYakuhai('Yakuhai: Chun', '役牌 中', 1, 1),
  seatWind('Seat Wind', '自風牌', 1, 1),
  roundWind('Round Wind', '場風牌', 1, 1),
  haitei('Haitei Raoyue', '海底摸月', 1, 1),
  houtei('Houtei Raoyui', '河底撈魚', 1, 1),
  rinshan('Rinshan Kaihou', '嶺上開花', 1, 1),
  chankan('Chankan', '槍槓', 1, 1),
  chiitoitsu('Chiitoitsu', '七対子', 2, 0),
  sanshokuDoujun('Sanshoku Doujun', '三色同順', 2, 1),
  ittsu('Ittsu', '一気通貫', 2, 1),
  chanta('Chanta', '混全帯幺九', 2, 1),
  toitoi('Toitoi', '対々和', 2, 2),
  sanankou('Sanankou', '三暗刻', 2, 2),
  sanshokuDoukou('Sanshoku Doukou', '三色同刻', 2, 2),
  sankantsu('Sankantsu', '三槓子', 2, 2),
  honroutou('Honroutou', '混老頭', 2, 2),
  shousangen('Shousangen', '小三元', 2, 2),
  honitsu('Honitsu', '混一色', 3, 2),
  junchan('Junchan', '純全帯幺九', 3, 2),
  ryanpeikou('Ryanpeikou', '二盃口', 3, 0),
  chinitsu('Chinitsu', '清一色', 6, 5),
  nagashiMangan('Nagashi Mangan', '流し満貫', 5, 5),
  // Yakuman.
  tenhou('Tenhou', '天和', 13, 0),
  chiihou('Chiihou', '地和', 13, 0),
  kokushi('Kokushi Musou', '国士無双', 13, 0),
  kokushi13('Kokushi Musou 13-wait', '国士無双十三面', 26, 0),
  suuankou('Suuankou', '四暗刻', 13, 0),
  suuankouTanki('Suuankou Tanki', '四暗刻単騎', 26, 0),
  daisangen('Daisangen', '大三元', 13, 13),
  shousuushii('Shousuushii', '小四喜', 13, 13),
  daisuushii('Daisuushii', '大四喜', 26, 26),
  tsuuiisou('Tsuuiisou', '字一色', 13, 13),
  chinroutou('Chinroutou', '清老頭', 13, 13),
  ryuuiisou('Ryuuiisou', '緑一色', 13, 13),
  chuuren('Chuuren Poutou', '九蓮宝燈', 13, 0),
  junseiChuuren('Junsei Chuuren Poutou', '純正九蓮宝燈', 26, 0),
  suukantsu('Suukantsu', '四槓子', 13, 13);

  const Yaku(this.en, this.kanji, this.closedHan, this.openHan);

  final String en;
  final String kanji;
  final int closedHan;

  /// 0 means the yaku needs a closed hand.
  final int openHan;

  bool get isYakuman => closedHan >= 13;
}

/// A scored yaku or dora line, for the breakdown screen and the tutor.
class YakuHan {
  const YakuHan(this.name, this.han, {this.yaku});

  /// A [Yaku] name, or 'dora' / 'aka' / 'ura'.
  final String name;
  final int han;
  final Yaku? yaku;

  Map<String, Object?> toJson() => {'name': name, 'han': han};
}

/// One fu item with its reason, for explanations.
class FuItem {
  const FuItem(this.reason, this.fu);

  final String reason;
  final int fu;

  Map<String, Object?> toJson() => {'reason': reason, 'fu': fu};
}

/// Payment for one win, before honba and sticks are added.
class Score {
  const Score({
    required this.yaku,
    required this.han,
    required this.fu,
    required this.fuItems,
    required this.yakumanLevel,
    required this.basePoints,
    required this.limit,
  });

  final List<YakuHan> yaku;
  final int han;
  final int fu;
  final List<FuItem> fuItems;

  /// 0 for a normal hand, n for an n-fold yakuman.
  final int yakumanLevel;
  final int basePoints;

  /// '', 'mangan', 'haneman', 'baiman', 'sanbaiman', 'kazoe yakuman', 'yakuman'…
  final String limit;

  bool get hasYaku => yaku.any((y) => y.yaku != null);

  Map<String, Object?> toJson() => {
    'yaku': [for (final y in yaku) y.toJson()],
    'han': han,
    'fu': fu,
    'fuItems': [for (final f in fuItems) f.toJson()],
    'yakuman': yakumanLevel,
    'base': basePoints,
    if (limit.isNotEmpty) 'limit': limit,
  };
}

/// Context the hand alone cannot tell.
class ScoreContext {
  const ScoreContext({
    required this.seatWind,
    required this.roundWind,
    required this.doraIndicators,
    this.uraIndicators = const [],
    this.akaDora = true,
    this.kuitan = true,
  });

  /// 0 East … 3 North.
  final int seatWind;
  final int roundWind;
  final List<Tile> doraIndicators;
  final List<Tile> uraIndicators;
  final bool akaDora;
  final bool kuitan;
}

// --- decomposition --------------------------------------------------------

enum _BlockType { run, triplet, kan, pair }

class _Block {
  const _Block(this.type, this.kind, {required this.open});

  final _BlockType type;
  final int kind;
  final bool open;

  bool get isSet => type != _BlockType.pair;
  bool get isTripletLike =>
      type == _BlockType.triplet || type == _BlockType.kan;
  bool get hasTerminalOrHonor => type == _BlockType.run
      ? kind % 9 == 0 || kind % 9 == 6
      : isTerminalOrHonor(kind);
  bool get allTerminalOrHonor =>
      type != _BlockType.run && isTerminalOrHonor(kind);
}

/// All ways to split concealed counts into one pair and sets.
List<List<_Block>> _decompose(List<int> c) {
  final out = <List<_Block>>[];
  for (var p = 0; p < 34; p++) {
    if (c[p] < 2) continue;
    c[p] -= 2;
    for (final sets in _sets(c, 0)) {
      out.add([_Block(_BlockType.pair, p, open: false), ...sets]);
    }
    c[p] += 2;
  }
  return out;
}

List<List<_Block>> _sets(List<int> c, int from) {
  var i = from;
  while (i < 34 && c[i] == 0) {
    i++;
  }
  if (i == 34) return [[]];
  final out = <List<_Block>>[];
  if (c[i] >= 3) {
    c[i] -= 3;
    for (final rest in _sets(c, i)) {
      out.add([_Block(_BlockType.triplet, i, open: false), ...rest]);
    }
    c[i] += 3;
  }
  if (i < 27 && i % 9 <= 6 && c[i + 1] > 0 && c[i + 2] > 0) {
    c[i]--;
    c[i + 1]--;
    c[i + 2]--;
    for (final rest in _sets(c, i)) {
      out.add([_Block(_BlockType.run, i, open: false), ...rest]);
    }
    c[i]++;
    c[i + 1]++;
    c[i + 2]++;
  }
  return out;
}

_Block _meldBlock(Meld m) => _Block(
  switch (m.type) {
    MeldType.chi => _BlockType.run,
    MeldType.pon => _BlockType.triplet,
    _ => _BlockType.kan,
  },
  m.kind,
  open: m.isOpen,
);

enum _Wait { ryanmen, kanchan, penchan, shanpon, tanki }

// --- scoring --------------------------------------------------------------

/// Best score for a winning hand, or a score with no yaku when it is not a
/// legal win. Dora only count when the hand has a yaku.
Score scoreWin(WinInfo w, ScoreContext ctx) {
  final concealed = kindCounts(w.hand);
  final melds = w.melds;
  final closed = melds.every((m) => !m.isOpen);
  final winKind = w.tile.kind;

  final candidates = <Score>[];

  final yakuman = _yakuman(w, ctx, concealed, closed);
  if (yakuman.isNotEmpty) {
    final level = yakuman.fold(0, (a, y) => a + y.han) ~/ 13;
    return Score(
      yaku: yakuman,
      han: level * 13,
      fu: 0,
      fuItems: const [],
      yakumanLevel: level,
      basePoints: 8000 * level,
      limit: level == 1 ? 'yakuman' : '${level}x yakuman',
    );
  }

  if (isChiitoitsu(concealed) && melds.isEmpty) {
    final yaku = [
      ..._situational(w, closed),
      const YakuHan('chiitoitsu', 2, yaku: Yaku.chiitoitsu),
      ..._colorAndTerminalYaku(concealed, closed, ctx),
    ];
    candidates.add(_finish(yaku, 25, const [FuItem('chiitoitsu', 25)], w, ctx));
  }

  for (final hand in _decompose([...concealed])) {
    // The winning tile can complete different blocks: try each reading.
    for (final (i, b) in hand.indexed) {
      final wait = _waitFor(b, winKind);
      if (wait == null) continue;
      final blocks = [
        for (final (j, x) in hand.indexed)
          // A ron-completed triplet counts as open for fu and sanankou.
          if (j == i && x.type == _BlockType.triplet && !w.tsumo)
            _Block(x.type, x.kind, open: true)
          else
            x,
        for (final m in melds) _meldBlock(m),
      ];
      candidates.add(_scoreRegular(w, ctx, blocks, wait, closed));
    }
  }

  // Highest points; ties (e.g. above mangan) prefer more han, then more fu.
  candidates.sort((a, b) {
    for (final d in [_value(b) - _value(a), b.han - a.han, b.fu - a.fu]) {
      if (d != 0) return d;
    }
    return 0;
  });
  return candidates.firstOrNull ?? _finish(const [], 0, const [], w, ctx);
}

int _value(Score s) => s.hasYaku ? s.basePoints : -1;

_Wait? _waitFor(_Block b, int k) {
  switch (b.type) {
    case _BlockType.pair:
      return b.kind == k ? _Wait.tanki : null;
    case _BlockType.triplet:
      return b.kind == k ? _Wait.shanpon : null;
    case _BlockType.kan:
      return null;
    case _BlockType.run:
      final pos = k - b.kind;
      if (pos < 0 || pos > 2) return null;
      if (pos == 1) return _Wait.kanchan;
      final lowEdge = b.kind % 9 == 0, highEdge = b.kind % 9 == 6;
      if (pos == 2 && lowEdge || pos == 0 && highEdge) return _Wait.penchan;
      return _Wait.ryanmen;
  }
}

Score _scoreRegular(
  WinInfo w,
  ScoreContext ctx,
  List<_Block> blocks,
  _Wait wait,
  bool closed,
) {
  final pair = blocks.firstWhere((b) => b.type == _BlockType.pair);
  final sets = blocks.where((b) => b.isSet).toList();
  final runs = sets.where((b) => b.type == _BlockType.run).toList();
  final triplets = sets.where((b) => b.isTripletLike).toList();
  final concealedTriplets = triplets.where((b) => !b.open).length;
  final yakuhaiPair = _yakuhaiCount(pair.kind, ctx) > 0;

  final yaku = <YakuHan>[..._situational(w, closed)];
  void add(Yaku y) =>
      yaku.add(YakuHan(y.name, closed ? y.closedHan : y.openHan, yaku: y));

  final isPinfu =
      closed && runs.length == 4 && !yakuhaiPair && wait == _Wait.ryanmen;
  if (isPinfu) add(Yaku.pinfu);

  if (closed) {
    final runKinds = [for (final r in runs) r.kind]..sort();
    final dupes = <int>{
      for (final k in runKinds)
        if (runKinds.where((x) => x == k).length >= 2) k,
    };
    final pairsOfRuns = dupes.fold(
      0,
      (a, k) => a + runKinds.where((x) => x == k).length ~/ 2,
    );
    if (pairsOfRuns == 2) {
      add(Yaku.ryanpeikou);
    } else if (pairsOfRuns == 1) {
      add(Yaku.iipeikou);
    }
  }

  for (final t in triplets) {
    switch (t.kind) {
      case 31:
        add(Yaku.hakuYakuhai);
      case 32:
        add(Yaku.hatsuYakuhai);
      case 33:
        add(Yaku.chunYakuhai);
    }
    if (t.kind == 27 + ctx.seatWind) add(Yaku.seatWind);
    if (t.kind == 27 + ctx.roundWind) add(Yaku.roundWind);
  }

  bool hasRun(int kind) => runs.any((r) => r.kind == kind);
  if (List.generate(
    7,
    (n) => n,
  ).any((n) => hasRun(n) && hasRun(9 + n) && hasRun(18 + n))) {
    add(Yaku.sanshokuDoujun);
  }
  if ([0, 9, 18].any((s) => hasRun(s) && hasRun(s + 3) && hasRun(s + 6))) {
    add(Yaku.ittsu);
  }

  for (var n = 0; n < 9; n++) {
    if ([0, 9, 18].every((s) => triplets.any((t) => t.kind == s + n))) {
      add(Yaku.sanshokuDoukou);
    }
  }

  if (triplets.length == 4) add(Yaku.toitoi);
  if (concealedTriplets == 3) add(Yaku.sanankou);
  if (triplets.where((t) => t.type == _BlockType.kan).length == 3) {
    add(Yaku.sankantsu);
  }

  final dragonTriplets = triplets.where((t) => t.kind >= 31).length;
  if (dragonTriplets == 2 && pair.kind >= 31) add(Yaku.shousangen);

  final allBlocks = [pair, ...sets];
  final anyHonor = allBlocks.any((b) => b.kind >= 27);
  if (runs.isNotEmpty && allBlocks.every((b) => b.hasTerminalOrHonor)) {
    add(anyHonor ? Yaku.chanta : Yaku.junchan);
  }

  final counts = List<int>.filled(34, 0);
  for (final b in allBlocks) {
    switch (b.type) {
      case _BlockType.run:
        counts[b.kind]++;
        counts[b.kind + 1]++;
        counts[b.kind + 2]++;
      case _BlockType.pair:
        counts[b.kind] += 2;
      default:
        counts[b.kind] += 3;
    }
  }
  yaku.addAll(_colorAndTerminalYaku(counts, closed, ctx));

  // --- fu
  final fuItems = <FuItem>[];
  var fu = 20;
  fuItems.add(const FuItem('base', 20));
  if (isPinfu && w.tsumo) {
    return _finish(yaku, 20, fuItems, w, ctx);
  }
  if (closed && !w.tsumo) {
    fu += 10;
    fuItems.add(const FuItem('closed ron', 10));
  }
  if (w.tsumo && !isPinfu) {
    fu += 2;
    fuItems.add(const FuItem('tsumo', 2));
  }
  for (final t in triplets) {
    var f = 2;
    if (isTerminalOrHonor(t.kind)) f *= 2;
    if (!t.open) f *= 2;
    if (t.type == _BlockType.kan) f *= 4;
    fu += f;
    final kind = t.type == _BlockType.kan ? 'kan' : 'triplet';
    fuItems.add(
      FuItem('${t.open ? 'open' : 'closed'} $kind ${kindName(t.kind)}', f),
    );
  }
  final pairFu = 2 * _yakuhaiCount(pair.kind, ctx);
  if (pairFu > 0) {
    fu += pairFu;
    fuItems.add(FuItem('yakuhai pair ${kindName(pair.kind)}', pairFu));
  }
  if (wait == _Wait.kanchan || wait == _Wait.penchan || wait == _Wait.tanki) {
    fu += 2;
    fuItems.add(FuItem('${wait.name} wait', 2));
  }
  if (fu == 20 && !closed) {
    fu = 30; // open pinfu shape
    fuItems.add(const FuItem('open pinfu', 10));
  }
  return _finish(yaku, ((fu + 9) ~/ 10) * 10, fuItems, w, ctx);
}

/// Double wind pairs give 4 fu.
int _yakuhaiCount(int kind, ScoreContext ctx) =>
    (kind >= 31 ? 1 : 0) +
    (kind == 27 + ctx.seatWind ? 1 : 0) +
    (kind == 27 + ctx.roundWind ? 1 : 0);

List<YakuHan> _situational(WinInfo w, bool closed) => [
  if (w.doubleRiichi) const YakuHan('doubleRiichi', 2, yaku: Yaku.doubleRiichi),
  if (w.riichi) const YakuHan('riichi', 1, yaku: Yaku.riichi),
  if (w.ippatsu) const YakuHan('ippatsu', 1, yaku: Yaku.ippatsu),
  if (w.tsumo && closed)
    const YakuHan('menzenTsumo', 1, yaku: Yaku.menzenTsumo),
  if (w.haitei) const YakuHan('haitei', 1, yaku: Yaku.haitei),
  if (w.houtei) const YakuHan('houtei', 1, yaku: Yaku.houtei),
  if (w.rinshan) const YakuHan('rinshan', 1, yaku: Yaku.rinshan),
  if (w.chankan) const YakuHan('chankan', 1, yaku: Yaku.chankan),
];

/// Yaku that depend only on which tiles are present (melds included).
List<YakuHan> _colorAndTerminalYaku(
  List<int> counts,
  bool closed,
  ScoreContext ctx,
) {
  final all = counts;
  final out = <YakuHan>[];
  void add(Yaku y) =>
      out.add(YakuHan(y.name, closed ? y.closedHan : y.openHan, yaku: y));
  final present = [
    for (var k = 0; k < 34; k++)
      if (all[k] > 0) k,
  ];
  if (present.every((k) => !isTerminalOrHonor(k)) && (closed || ctx.kuitan)) {
    add(Yaku.tanyao);
  }
  if (present.every(isTerminalOrHonor) &&
      present.any((k) => k < 27) &&
      present.any((k) => k >= 27)) {
    add(Yaku.honroutou);
  }
  final suits = {
    for (final k in present)
      if (k < 27) k ~/ 9,
  };
  final honors = present.any((k) => k >= 27);
  if (suits.length == 1) add(honors ? Yaku.honitsu : Yaku.chinitsu);
  return out;
}

List<YakuHan> _yakuman(
  WinInfo w,
  ScoreContext ctx,
  List<int> concealed,
  bool closed,
) {
  final out = <YakuHan>[];
  void add(Yaku y) => out.add(YakuHan(y.name, y.closedHan, yaku: y));
  final all = [...concealed];
  for (final m in w.melds) {
    for (final t in m.tiles) {
      all[t.kind]++;
    }
  }
  final present = [
    for (var k = 0; k < 34; k++)
      if (all[k] > 0) k,
  ];
  final k = w.tile.kind;

  if (w.tenhou) add(Yaku.tenhou);
  if (w.chiihou) add(Yaku.chiihou);

  if (isKokushi(concealed)) {
    add(concealed[k] == 2 ? Yaku.kokushi13 : Yaku.kokushi);
    return out;
  }

  final hands = _decompose([...concealed]);
  if (hands.isEmpty && !isChiitoitsu(concealed)) return out;

  if (closed && w.melds.isEmpty) {
    final suit =
        present.isNotEmpty &&
        present.every((x) => x < 27 && x ~/ 9 == present.first ~/ 9);
    if (suit) {
      final base = present.first ~/ 9 * 9;
      final c = [for (var n = 0; n < 9; n++) all[base + n]];
      final shape =
          c[0] >= 3 &&
          c[8] >= 3 &&
          [for (var n = 1; n < 8; n++) c[n] >= 1].every((x) => x);
      if (shape) {
        final before = [...c];
        before[k - base]--;
        final pure =
            before[0] == 3 &&
            before[8] == 3 &&
            [for (var n = 1; n < 8; n++) before[n] == 1].every((x) => x);
        add(pure ? Yaku.junseiChuuren : Yaku.chuuren);
      }
    }
  }

  // Suuankou: four concealed triplets; on ron the winning tile must finish the pair.
  final concealedKans = w.melds.where((m) => m.type == MeldType.ankan).length;
  final openMelds = w.melds.where((m) => m.isOpen).length;
  if (openMelds == 0) {
    for (final h in hands) {
      final trip = h.where((b) => b.type == _BlockType.triplet).toList();
      if (trip.length + concealedKans != 4) continue;
      final pair = h.firstWhere((b) => b.type == _BlockType.pair);
      if (pair.kind == k) {
        add(Yaku.suuankouTanki);
        break;
      }
      if (w.tsumo) {
        add(Yaku.suuankou);
        break;
      }
    }
  }

  final dragons = [31, 32, 33];
  if (dragons.every((d) => all[d] >= 3)) add(Yaku.daisangen);
  final winds = [27, 28, 29, 30];
  final windTriplets = winds.where((x) => all[x] >= 3).length;
  final windPair = winds.any((x) => all[x] == 2);
  if (windTriplets == 4) {
    add(Yaku.daisuushii);
  } else if (windTriplets == 3 && windPair) {
    add(Yaku.shousuushii);
  }
  if (present.every((x) => x >= 27)) add(Yaku.tsuuiisou);
  if (present.every((x) => x < 27 && isTerminalOrHonor(x))) {
    add(Yaku.chinroutou);
  }
  const green = {19, 20, 21, 23, 25, 32};
  if (present.every(green.contains)) add(Yaku.ryuuiisou);
  if (w.melds.where((m) => m.isKan).length == 4) add(Yaku.suukantsu);

  // Tenhou/chiihou alone still need a complete hand, which we have.
  return out;
}

Score _finish(
  List<YakuHan> yaku,
  int fu,
  List<FuItem> fuItems,
  WinInfo w,
  ScoreContext ctx,
) {
  if (yaku.isEmpty) {
    return Score(
      yaku: const [],
      han: 0,
      fu: fu,
      fuItems: fuItems,
      yakumanLevel: 0,
      basePoints: 0,
      limit: '',
    );
  }
  final lines = [...yaku];
  final all = [...w.hand, for (final m in w.melds) ...m.tiles];
  int doraOf(List<Tile> indicators) => indicators.fold(
    0,
    (a, ind) => a + all.where((t) => t.kind == doraKind(ind.kind)).length,
  );
  final dora = doraOf(ctx.doraIndicators);
  if (dora > 0) lines.add(YakuHan('dora', dora));
  final aka = ctx.akaDora ? all.where((t) => t.isRed).length : 0;
  if (aka > 0) lines.add(YakuHan('aka', aka));
  if (w.riichi || w.doubleRiichi) {
    final ura = doraOf(ctx.uraIndicators);
    if (ura > 0) lines.add(YakuHan('ura', ura));
  }
  final han = lines.fold(0, (a, y) => a + y.han);
  final (base, limit) = basePoints(han, fu);
  return Score(
    yaku: lines,
    han: han,
    fu: fu,
    fuItems: fuItems,
    yakumanLevel: 0,
    basePoints: base,
    limit: limit,
  );
}

/// Kind that [indicator] makes dora (the next one in its suit or group).
int doraKind(int indicator) {
  if (indicator < 27) return indicator ~/ 9 * 9 + (indicator % 9 + 1) % 9;
  if (indicator < 31) return 27 + (indicator - 27 + 1) % 4;
  return 31 + (indicator - 31 + 1) % 3;
}

/// Base points and limit name; no kiriage mangan, kazoe capped at yakuman.
(int, String) basePoints(int han, int fu) {
  if (han >= 13) return (8000, 'kazoe yakuman');
  if (han >= 11) return (6000, 'sanbaiman');
  if (han >= 8) return (4000, 'baiman');
  if (han >= 6) return (3000, 'haneman');
  if (han >= 5) return (2000, 'mangan');
  final b = fu * (1 << (2 + han));
  return b >= 2000 ? (2000, 'mangan') : (b, '');
}

int _ceil100(int x) => (x + 99) ~/ 100 * 100;

/// Points each seat pays to [winner]; positive entries are payments made.
/// Honba add 300 per stack; the riichi sticks go to the winner separately.
List<int> payments({
  required int winner,
  required int? from,
  required int dealer,
  required int basePoints,
  required int honba,
}) {
  final pay = List<int>.filled(4, 0);
  final isDealer = winner == dealer;
  if (from != null) {
    pay[from] = _ceil100(basePoints * (isDealer ? 6 : 4)) + 300 * honba;
  } else {
    for (var s = 0; s < 4; s++) {
      if (s == winner) continue;
      final mult = isDealer || s == dealer ? 2 : 1;
      pay[s] = _ceil100(basePoints * mult) + 100 * honba;
    }
  }
  return pay;
}
