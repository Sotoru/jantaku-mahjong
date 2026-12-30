enum MultiRon {
  /// Only the first ronner after the discarder wins.
  atamahane,

  /// Every ronner wins.
  multiple,
}

class Rules {
  const Rules({this.multiRon = MultiRon.atamahane});

  final MultiRon multiRon;

  Map<String, Object?> toJson() => {'multiRon': multiRon.name};

  factory Rules.fromJson(Map<String, Object?> j) =>
      Rules(multiRon: MultiRon.values.byName(j['multiRon'] as String));
}

/// Everything needed to replay a hand: setup plus the command list.
class KyokuSetup {
  const KyokuSetup({
    required this.seed,
    this.dealer = 0,
    this.roundWind = 0,
    this.honba = 0,
    this.riichiSticks = 0,
    this.scores = const [25000, 25000, 25000, 25000],
    this.rules = const Rules(),
    this.wall,
  });

  final int seed;
  final int dealer;

  /// 0 East, 1 South, 2 West, 3 North.
  final int roundWind;
  final int honba;
  final int riichiSticks;
  final List<int> scores;
  final Rules rules;

  /// Explicit 136-tile order (tests, lessons, puzzles); else shuffled from [seed].
  final List<int>? wall;

  /// Without [secret], seed and wall are left out: they reveal every tile.
  Map<String, Object?> toJson({bool secret = true}) => {
    if (secret) 'seed': seed,
    'dealer': dealer,
    'roundWind': roundWind,
    'honba': honba,
    'riichiSticks': riichiSticks,
    'scores': scores,
    'rules': rules.toJson(),
    if (secret && wall != null) 'wall': wall,
  };

  factory KyokuSetup.fromJson(Map<String, Object?> j) => KyokuSetup(
    seed: j['seed'] as int,
    dealer: j['dealer'] as int,
    roundWind: j['roundWind'] as int,
    honba: j['honba'] as int,
    riichiSticks: j['riichiSticks'] as int,
    scores: [for (final s in j['scores'] as List) s as int],
    rules: Rules.fromJson(j['rules'] as Map<String, Object?>),
    wall: (j['wall'] as List?)?.cast<int>(),
  );
}
