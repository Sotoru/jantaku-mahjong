// Renders the app icon (a red dragon tile on the table felt) to
// assets/icon/icon.png. Run: flutter test tool/icon_test.dart, then
// dart run flutter_launcher_icons.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:jantaku_mahjong/ui/tile.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('render icon', (t) async {
    final key = GlobalKey();
    const chun = Tile(33 * 4);
    await t.runAsync(() async {
      final loader = SvgAssetLoader(tileAsset(chun));
      await svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    });
    t.view.physicalSize = const Size(1024, 1024);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Container(
          color: const Color(0xFF14532D),
          alignment: Alignment.center,
          child: Transform.rotate(
            angle: -0.08,
            child: const TileView(chun, width: 560),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('assets/icon/icon.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
