import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'labels.dart';
import 'tile.dart';
import 'theme.dart';

/// One puzzle: the question, tappable tiles or point choices, then the
/// answer with its explanation.
class PuzzleView extends ConsumerStatefulWidget {
  const PuzzleView({
    super.key,
    required this.puzzle,
    required this.onAnswered,
    required this.onNext,
  });

  final Puzzle puzzle;
  final ValueChanged<bool> onAnswered;
  final VoidCallback onNext;

  @override
  ConsumerState<PuzzleView> createState() => _PuzzleViewState();
}

class _PuzzleViewState extends ConsumerState<PuzzleView> {
  final _picked = <int>{};
  bool? _correct;

  Puzzle get p => widget.puzzle;

  void _answer() {
    final ok = p.check(_picked);
    setState(() => _correct = ok);
    widget.onAnswered(ok);
  }

  void _pick(int v) {
    if (_correct != null) return;
    setState(() {
      if (p.kind == PuzzleKind.waits) {
        _picked.contains(v) ? _picked.remove(v) : _picked.add(v);
      } else {
        _picked
          ..clear()
          ..add(v);
      }
    });
    if (p.kind != PuzzleKind.waits) _answer();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) => _page(l, box.maxWidth));
  }

  Widget _page(AppLocalizations l, double width) {
    // 14 tiles plus their 3 px selection borders on one row.
    final w = ((width - 14 * 8) / 14.5).clamp(18.0, 44.0);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.md,
        children: [
          Text(_question(l), style: Theme.of(context).textTheme.titleMedium),
          ..._body(l, w),
          if (p.kind == PuzzleKind.waits && _correct == null)
            FilledButton(
              onPressed: _picked.isEmpty ? null : _answer,
              child: Text(l.check),
            ),
          if (_correct != null) ..._result(l, w),
        ],
      ),
    );
  }

  String _question(AppLocalizations l) => switch (p.kind) {
    PuzzleKind.waits => l.qWaits,
    PuzzleKind.discard => l.qDiscard,
    PuzzleKind.score => l.qScore(p.dealer ? l.dealerRon : l.nonDealerRon),
    PuzzleKind.defense => l.qDefense,
  };

  List<Widget> _body(AppLocalizations l, double w) {
    switch (p.kind) {
      case PuzzleKind.waits:
        return [
          _hand(w, tappable: false),
          Text(l.pickWaits),
          // One button per kind of the hand's suits and honors.
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final k in _candidateKinds())
                _toggle(k, TileView(Tile(k * 4 + 1), width: w * 0.8)),
            ],
          ),
        ];
      case PuzzleKind.discard:
        return [_hand(w, tappable: true)];
      case PuzzleKind.score:
        return [
          Wrap(
            spacing: Space.lg,
            runSpacing: Space.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  for (final t in p.hand) TileView(t, width: w * 0.8),
                  SizedBox(width: w * 0.3),
                  TileView(p.win, width: w * 0.8, highlight: true),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.sm,
                children: [
                  Text(l.doraIndicator),
                  for (final t in p.dora) TileView(t, width: w * 0.7),
                ],
              ),
            ],
          ),
          Text(
            [
              if (p.riichi) 'Riichi',
              p.dealer ? l.dealer : l.nonDealer,
              l.roundEastSeat(p.dealer ? l.wind0 : l.wind1),
            ].join(' · '),
          ),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final c in p.choices)
                _choice(
                  c,
                  Text('$c', style: Theme.of(context).textTheme.titleMedium),
                ),
            ],
          ),
        ];
      case PuzzleKind.defense:
        return [
          Text(l.riichiRiver),
          Wrap(
            children: [
              for (final (i, t) in p.river.indexed)
                TileView(t, width: w * 0.7, sideways: i == p.river.length - 1),
            ],
          ),
          Text(l.yourHand),
          _hand(w, tappable: true),
        ];
    }
  }

  List<int> _candidateKinds() {
    final suits = {for (final t in p.hand) t.kind < 27 ? t.kind ~/ 9 : 3};
    return [
      for (var k = 0; k < 34; k++)
        if (suits.contains(k < 27 ? k ~/ 9 : 3)) k,
    ];
  }

  Widget _hand(double w, {required bool tappable}) => Wrap(
    children: [
      for (final t in p.hand)
        tappable
            ? _choice(t.kind, TileView(t, width: w), tile: true)
            : TileView(t, width: w),
    ],
  );

  /// A selectable answer; after answering, right ones turn green and a
  /// wrong pick red.
  Widget _choice(int v, Widget child, {bool tile = false}) {
    Color? color;
    if (_correct != null) {
      if (p.answer.contains(v)) {
        color = Palette.good;
      } else if (_picked.contains(v)) {
        color = Palette.bad;
      }
    }
    return InkWell(
      onTap: () => _pick(v),
      child: Container(
        padding: EdgeInsets.all(tile ? Space.joint : Space.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: color ?? (tile ? Colors.transparent : Palette.outline),
            width: 3,
          ),
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        child: child,
      ),
    );
  }

  Widget _toggle(int k, Widget child) {
    Color border = Colors.transparent;
    if (_correct != null) {
      if (p.answer.contains(k)) {
        border = Palette.good;
      } else if (_picked.contains(k)) {
        border = Palette.bad;
      }
    } else if (_picked.contains(k)) {
      border = Palette.focus;
    }
    return InkWell(
      onTap: () => _pick(k),
      child: Container(
        padding: const EdgeInsets.all(Space.joint),
        decoration: BoxDecoration(
          border: Border.all(color: border, width: 3),
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        child: child,
      ),
    );
  }

  List<Widget> _result(AppLocalizations l, double w) {
    final kanji = ref.read(settingsProvider).kanji;
    return [
      Text(
        _correct! ? l.correct : l.wrong,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: _correct! ? Palette.good : Palette.bad,
        ),
      ),
      ..._explain(l, kanji),
      FilledButton(
        autofocus: true,
        onPressed: widget.onNext,
        child: Text(l.nextPuzzle),
      ),
    ];
  }

  List<Widget> _explain(AppLocalizations l, bool kanji) {
    switch (p.kind) {
      case PuzzleKind.waits:
        return [Text(l.answerWaits(p.answer.map(kindName).join(' ')))];
      case PuzzleKind.discard:
        final t = p.discardTable.entries.toList()
          ..sort((a, b) {
            final s = a.value.shanten - b.value.shanten;
            return s != 0 ? s : b.value.ukeire - a.value.ukeire;
          });
        return [
          Text(l.answerDiscard),
          Table(
            columnWidths: const {0: IntrinsicColumnWidth()},
            children: [
              TableRow(
                children: [
                  Text(l.colDiscard),
                  Text(l.colShanten),
                  Text(l.colUseful),
                ],
              ),
              for (final e in t.take(6))
                TableRow(
                  decoration: p.answer.contains(e.key)
                      ? BoxDecoration(
                          color: Palette.good.withValues(alpha: 0.15),
                        )
                      : null,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        right: Space.md,
                        bottom: Space.xxs,
                      ),
                      child: TileView(Tile(e.key * 4 + 1), width: 22),
                    ),
                    Text('${e.value.shanten}'),
                    Text('${e.value.ukeire}'),
                  ],
                ),
            ],
          ),
        ];
      case PuzzleKind.score:
        final s = p.score!;
        return [
          for (final y in s.yaku)
            Text('• ${yakuName(y, kanji: kanji)}: ${y.han} han'),
          Text(
            s.limit.isEmpty
                ? l.hanFu(s.han, s.fu)
                : '${l.hanFu(s.han, s.fu)} · ${limitName(s.limit, kanji: kanji)}',
          ),
          Text(l.answerScore(p.answer.single)),
        ];
      case PuzzleKind.defense:
        return [Text(l.answerDefense(p.answer.map(kindName).join(' ')))];
    }
  }
}
