import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_ai/jantaku_ai.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../game/controller.dart';
import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'tile.dart';

String moveName(AppLocalizations l, Command c) => switch (c) {
  Discard(:final tile, riichi: true) => l.moveRiichi(tile.name),
  Discard(:final tile) => tile.name,
  Tsumo() => l.actTsumo,
  Ron() => l.actRon,
  Pon(:final tiles) => '${l.actPon} ${tiles.first.name}',
  Chi(:final tiles) => '${l.actChi} ${tiles.map((t) => t.name).join(' ')}',
  Kan(:final kind) => '${l.actKan} ${kindName(kind)}',
  Daiminkan() => l.actKan,
  Pass() => l.movePass,
};

String hintText(AppLocalizations l, Hint h, Advice a) {
  final best = a.best;
  final tile = best is Discard ? best.tile.name : '';
  return switch (h) {
    Hint.win => l.hintWin,
    Hint.tenpai => l.hintTenpai,
    Hint.efficiency => l.hintEfficiency(a.choices.firstOrNull?.ukeire ?? 0),
    Hint.isolated => l.hintIsolated(tile),
    Hint.furiten => l.hintFuriten,
    Hint.noYaku => l.hintNoYaku,
    Hint.riichi => l.hintRiichi,
    Hint.dama => l.hintDama,
    Hint.fold => l.hintFold,
    Hint.push => l.hintPush,
    Hint.genbutsu => l.hintGenbutsu(tile),
    Hint.suji => l.hintSuji(tile),
    Hint.callYakuhai => l.hintCallYakuhai,
    Hint.callSpeed => l.hintCallSpeed,
    Hint.passNoYaku => l.hintPassNoYaku,
    Hint.passSlow => l.hintPassSlow,
    Hint.passDefend => l.hintPassDefend,
    Hint.kan => l.hintKan,
  };
}

String verdictText(AppLocalizations l, Verdict v) {
  final best = moveName(l, v.advice.best);
  return switch (v.grade) {
    Grade.best => l.gradeBest,
    Grade.good => l.gradeGood,
    Grade.inaccuracy => l.gradeInaccuracy(best),
    Grade.mistake => l.gradeMistake(best),
  };
}

Color gradeColor(Grade g) => switch (g) {
  Grade.best => Colors.green.shade300,
  Grade.good => Colors.lightGreen.shade200,
  Grade.inaccuracy => Colors.amber.shade300,
  Grade.mistake => Colors.red.shade300,
};

/// Hand status, the verdict on the last move and the tutor's advice. In
/// coach mode the advice waits for a tap; in guided mode it is always shown.
class TutorPanel extends ConsumerStatefulWidget {
  const TutorPanel({super.key, required this.snap});

  final GameSnapshot snap;

  @override
  ConsumerState<TutorPanel> createState() => _TutorPanelState();
}

class _TutorPanelState extends ConsumerState<TutorPanel> {
  /// Coach mode: the advice the player asked to see.
  Advice? _revealed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final assist = ref.watch(settingsProvider.select((s) => s.assist));
    final snap = widget.snap;
    final a = snap.advice;
    final last = snap.verdicts.lastOrNull;
    final show = a != null && (assist == Assist.guided || _revealed == a);
    const white = TextStyle(color: Colors.white);
    return DefaultTextStyle(
      style: white,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Text(
            l.tutor,
            style: Theme.of(context).textTheme.titleMedium!.merge(white),
          ),
          if (_status(l, snap) case final s?) Text(s),
          if (last != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                verdictText(l, last),
                style: TextStyle(color: gradeColor(last.grade)),
              ),
            ),
          if (a != null && !show)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(l.showAdvice),
                onPressed: () => setState(() => _revealed = a),
              ),
            ),
          if (show) ..._advice(l, a),
        ],
      ),
    );
  }

  String? _status(AppLocalizations l, GameSnapshot snap) {
    final v = snap.view;
    if (v == null || snap.seat < 0) return null;
    final c = kindCounts(v.hand);
    final s = shanten(c);
    if (v.hand.length % 3 == 1 && s == 0) {
      return l.tenpaiOn(waitKinds(c).map(kindName).join(' '));
    }
    // With 14 tiles this is the shanten after the best discard.
    return s <= 0 ? null : l.shantenN(s);
  }

  List<Widget> _advice(AppLocalizations l, Advice a) => [
    const SizedBox(height: 6),
    Text(
      l.suggest(moveName(l, a.best)),
      style: const TextStyle(
        color: Colors.amberAccent,
        fontWeight: FontWeight.bold,
      ),
    ),
    for (final h in a.hints) Text('• ${hintText(l, h, a)}'),
    if (a.choices.length > 1) ...[
      const SizedBox(height: 6),
      Table(
        columnWidths: const {0: IntrinsicColumnWidth()},
        children: [
          TableRow(
            children: [
              for (final h in [
                l.colDiscard,
                l.colShanten,
                l.colUseful,
                l.colRisk,
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(h, style: const TextStyle(color: Colors.white70)),
                ),
            ],
          ),
          for (final c in a.choices.take(5))
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TileView(c.discard.tile, width: 18),
                  ),
                ),
                Text('${c.shanten}'),
                Text('${c.ukeire}'),
                Text('${(c.dealIn * 100).round()}%'),
              ],
            ),
        ],
      ),
    ],
  ];
}

/// One line for narrow screens: the verdict or the suggestion. Tap for the
/// full panel.
class TutorStrip extends ConsumerWidget {
  const TutorStrip({super.key, required this.snap});

  final GameSnapshot snap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final assist = ref.watch(settingsProvider.select((s) => s.assist));
    final a = snap.advice;
    final last = snap.verdicts.lastOrNull;
    final text = a != null && assist == Assist.guided
        ? '${l.suggest(moveName(l, a.best))}'
              '${a.hints.isEmpty ? '' : ' — ${hintText(l, a.hints.first, a)}'}'
        : last != null
        ? verdictText(l, last)
        : l.tutor;
    final color = a != null && assist == Assist.guided
        ? Colors.amberAccent
        : last != null
        ? gradeColor(last.grade)
        : Colors.white70;
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF0F3D21),
        builder: (_) => Consumer(
          builder: (context, ref, _) {
            final s = ref.watch(gameProvider);
            return s == null ? const SizedBox() : TutorPanel(snap: s);
          },
        ),
      ),
      child: SizedBox(
        height: 22,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Icon(Icons.school, size: 16, color: color),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
