import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens take colours, spacing, radii and type from lib/ui/theme.dart
/// (see docs/DESIGN.md), so a new value has to be named there first.
/// Sizes derived from the tile width (`w * 0.3`) are layout, not tokens,
/// and are allowed.
void main() {
  final files = [
    for (final f in Directory('lib/ui').listSync().whereType<File>())
      if (!f.path.endsWith('theme.dart')) f,
  ];

  List<String> offenders(RegExp rule) => [
    for (final f in files)
      for (final (i, line) in f.readAsLinesSync().indexed)
        if (rule.hasMatch(line)) '${f.path}:${i + 1}: ${line.trim()}',
  ];

  test('no inline colours', () {
    expect(offenders(RegExp(r'Color\(0x|Colors\.(?!transparent\b)\w+')), []);
  });

  test('no literal spacing', () {
    expect(
      offenders(
        RegExp(
          r'EdgeInsets\.\w+\([^)]*(?<![\w.*] ?)\b\d+(\.\d+)?\b(?! ?\*)'
          r'|SizedBox\((height|width): \d+(\.\d+)?\)'
          r'|\b(run)?[sS]pacing: \d',
        ),
      ),
      [],
    );
  });

  test('no literal radii or page widths', () {
    expect(
      offenders(
        RegExp(r'BorderRadius\.circular\(\d|BoxConstraints\(maxWidth: \d'),
      ),
      [],
    );
  });

  test('no fixed font sizes', () {
    expect(offenders(RegExp(r'fontSize: \d')), []);
  });
}
