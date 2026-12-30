import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'settings.dart';
import 'ui/menu.dart';

void main() => runApp(const ProviderScope(child: JantakuApp()));

class JantakuApp extends ConsumerWidget {
  const JantakuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1B5E20)),
      locale: switch (s.lang) {
        Lang.system => null,
        Lang.it => const Locale('it'),
        Lang.en => const Locale('en'),
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      themeAnimationDuration: s.reduceMotion
          ? Duration.zero
          : kThemeAnimationDuration,
      home: const MenuScreen(),
    );
  }
}
