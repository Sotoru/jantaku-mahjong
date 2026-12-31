import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'net/host_server.dart';
import 'settings.dart';
import 'ui/lan.dart';
import 'ui/menu.dart';

/// When a host's app served this web page (port 47210 or a `/ws` peer),
/// the room to join is the page's own origin.
Uri? servedByHost() {
  if (!kIsWeb) return null;
  final b = Uri.base;
  if (b.host.isEmpty || b.host.endsWith('github.io')) return null;
  if (b.port != HostServer.defaultPort &&
      !b.fragment.startsWith('code=') &&
      b.fragment != 'join') {
    return null;
  }
  return Uri(
    scheme: b.scheme == 'https' ? 'wss' : 'ws',
    host: b.host,
    port: b.port,
    path: '/ws',
  );
}

void main() => runApp(const ProviderScope(child: JantakuApp()));

class JantakuApp extends ConsumerWidget {
  const JantakuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      theme: jantakuTheme(),
      builder: (context, child) =>
          DecoratedBox(decoration: feltGradient, child: child),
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
      home: servedByHost() == null
          ? const MenuScreen()
          : JoinScreen(
              initialUri: servedByHost(),
              initialCode: Uri.base.fragment.startsWith('code=')
                  ? Uri.base.fragment.substring(5)
                  : null,
            ),
    );
  }
}
