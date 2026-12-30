import 'package:material_ui/material_ui.dart';

/// A text in both app languages. Long teaching content lives in Dart rather
/// than in the ARB files, which stay for short UI strings.
typedef Bi = ({String it, String en});

extension BiText on Bi {
  String of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'it' ? it : en;
}
