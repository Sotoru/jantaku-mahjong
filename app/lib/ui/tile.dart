import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../settings.dart';
import 'theme.dart';

const _honors = ['Ton', 'Nan', 'Shaa', 'Pei', 'Haku', 'Hatsu', 'Chun'];

String tileAsset(Tile t) {
  final k = t.kind;
  final name = k >= 27
      ? _honors[k - 27]
      : '${['Man', 'Pin', 'Sou'][k ~/ 9]}${k % 9 + 1}${t.isRed ? '-Dora' : ''}';
  return 'assets/tiles/$name.svg';
}

/// Short corner label: number and suit letter (3m, 5p, 7s), honours by
/// their riichi names, which the table also uses for calls.
String tileLabel(Tile t) {
  final k = t.kind;
  return k >= 27 ? _honors[k - 27] : '${k % 9 + 1}${'mps'[k ~/ 9]}';
}

/// A tile with a Flutter-drawn body: ivory face over a thick green back,
/// like the Yakuza tables. [width] sets the size; the face is 3:4.
class TileView extends ConsumerWidget {
  const TileView(
    this.tile, {
    super.key,
    required this.width,
    this.faceDown = false,
    this.sideways = false,
    this.dim = false,
    this.raised = false,
    this.highlight = false,
  });

  final Tile? tile;
  final double width;
  final bool faceDown, sideways, dim, raised, highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = width * 4 / 3;
    final labels = ref.watch(settingsProvider.select((s) => s.tileLabels));
    final depth = width * 0.12;
    final radius = BorderRadius.circular(width * 0.12);
    final art = faceDown || tile == null
        ? null
        : Padding(
            padding: EdgeInsets.all(width * 0.06),
            child: SvgPicture.asset(tileAsset(tile!), fit: BoxFit.contain),
          );
    final face = art == null || !labels
        ? art
        : Stack(
            fit: StackFit.expand,
            children: [
              art,
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  margin: EdgeInsets.all(width * 0.04),
                  padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                  constraints: BoxConstraints(maxWidth: width * 0.9),
                  decoration: BoxDecoration(
                    color: Palette.ivory.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(width * 0.06),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tileLabel(tile!),
                      style: TextStyle(
                        fontSize: width * 0.28,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Palette.feltDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
    Widget body = Container(
      width: width,
      height: h + depth,
      decoration: BoxDecoration(
        color: Palette.tileBack,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            blurRadius: 1.5,
            offset: Offset(0, 1),
            color: Palette.shadow,
          ),
        ],
      ),
      alignment: Alignment.topCenter,
      child: Container(
        width: width,
        height: h,
        decoration: BoxDecoration(
          color: faceDown ? Palette.tileFaceDown : Palette.ivory,
          borderRadius: radius,
          border: Border.all(
            color: highlight ? Palette.focus : Palette.ivoryEdge,
            width: highlight ? 2 : 0.6,
          ),
        ),
        child: face,
      ),
    );
    if (dim) body = Opacity(opacity: 0.45, child: body);
    if (sideways) body = RotatedBox(quarterTurns: 1, child: body);
    if (raised) {
      body = Transform.translate(offset: Offset(0, -width * 0.3), child: body);
    }
    final label = tile == null || faceDown ? null : tile!.name;
    return Semantics(label: label, child: body);
  }
}
