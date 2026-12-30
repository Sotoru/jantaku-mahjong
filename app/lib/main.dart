import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jantaku_engine/jantaku_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ProviderScope(child: JantakuApp()));

class JantakuApp extends StatelessWidget {
  const JantakuApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Jantaku Mahjong',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF1B5E20)),
    home: const Scaffold(
      body: Center(child: Text('Jantaku Mahjong · protocol v$protocolVersion')),
    ),
  );
}
