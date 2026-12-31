import 'package:material_ui/material_ui.dart';

/// Design tokens and the app theme. docs/DESIGN.md explains when to use each;
/// screens take colours, radii and spacing from here, never inline values.
abstract final class Palette {
  /// Felt greens, light to dark.
  static const feltGlow = Color(0xFF2C6A40);
  static const felt = Color(0xFF1F4D2E);

  /// The table and page edges; web/index.html repeats it for Safari's bars.
  static const feltEdge = Color(0xFF14532D);
  static const feltDeep = Color(0xFF0F3D21);
  static const feltDark = Color(0xFF12301C);

  static const gold = Color(0xFFE8C468);

  /// Ink on the felt.
  static const text = Colors.white;
  static const textMuted = Colors.white70;
  static const textFaint = Colors.white54;

  /// Translucent layers on the felt, from cards to scrims.
  static final surface = Colors.white.withValues(alpha: 0.07);
  static final well = Colors.black.withValues(alpha: 0.16);
  static final wellStrong = Colors.black.withValues(alpha: 0.28);
  static const scrim = Colors.black54;
  static const outline = Colors.white12;
  static const track = Colors.white24;

  /// Whose turn it is, the tutor's pick, a selected tile.
  static const focus = Colors.orangeAccent;

  /// Points and the tutor's voice.
  static const score = Colors.amberAccent;
  static const assist = Colors.lightBlueAccent;

  /// The dealer's wind and the riichi stick's dot.
  static const dealer = Colors.redAccent;

  /// Outcomes, readable on the dark felt.
  static const good = Color(0xFF81C784);
  static const fair = Color(0xFFC5E1A5);
  static const warn = Color(0xFFFFD54F);
  static const bad = Color(0xFFE57373);

  /// Tile body.
  static const ivory = Color(0xFFFBF6E9);
  static const ivoryEdge = Color(0xFFCFC6AE);
  static const tileBack = Color(0xFF1E6B3A);
  static const tileFaceDown = Color(0xFF2E8B57);
  static const shadow = Colors.black38;

  static const qrPaper = Colors.white;
}

/// Spacing on a 4 px grid.
abstract final class Space {
  /// The hairline between tiles in a row, like the joint on a real table.
  static const joint = 1.0;
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 32.0;
}

/// Widest a page's content grows on tablets and desktop.
abstract final class Widths {
  /// Menus, forms and settings.
  static const page = 560.0;

  /// Lists with tiles in them: lessons, replays, hand results.
  static const wide = 720.0;
}

/// Tap targets.
abstract final class Sizes {
  /// Smallest height of a button meant for thumbs.
  static const touch = 48.0;
}

abstract final class Radii {
  /// Sticks, small marks.
  static const xs = 2.0;

  /// Highlights around tiles and answers.
  static const sm = 6.0;

  /// Cards, panels, sheets.
  static const md = 12.0;

  /// Chips, badges, pills.
  static const pill = 20.0;
}

/// A titled group of rows, used for settings and forms. Rows are usually
/// ListTiles; [padded] wraps them for fields and buttons that need margins.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.padded = false,
  });

  final String title;
  final List<Widget> children;
  final bool padded;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: Space.lg),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.lg,
            Space.lg,
            Space.xs,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: Palette.gold),
          ),
        ),
        if (padded)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.sm,
              Space.lg,
              Space.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: children,
            ),
          )
        else ...[
          ...children,
          const SizedBox(height: Space.sm),
        ],
      ],
    ),
  );
}

/// The radial felt behind every screen but the table. It reaches feltEdge
/// before the top and bottom, so notch and home indicator match the bars.
const feltGradient = BoxDecoration(
  gradient: RadialGradient(
    radius: 0.9,
    colors: [Palette.feltGlow, Palette.feltEdge],
  ),
);

ThemeData jantakuTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Palette.felt,
        brightness: Brightness.dark,
      ).copyWith(
        primary: Palette.gold,
        onPrimary: Palette.feltDark,
        secondary: Palette.gold,
        onSecondary: Palette.feltDark,
        error: Palette.bad,
        surface: Palette.feltDeep,
        onSurface: Palette.text,
        outline: Palette.outline,
      );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Radii.pill),
  );
  // Text styles below build on the default dark typography, so they keep the
  // app font and sizes.
  final base = ThemeData(colorScheme: scheme);
  return ThemeData(
    colorScheme: scheme,
    // Transparent so the felt painted under every route shows through.
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Palette.gold,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values)
          p: const FadeForwardsPageTransitionsBuilder(
            backgroundColor: Palette.feltDark,
          ),
      },
    ),
    listTileTheme: const ListTileThemeData(iconColor: Palette.gold),
    cardTheme: CardThemeData(
      color: Palette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: const BorderSide(color: Palette.outline),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.feltDeep,
      surfaceTintColor: Colors.transparent,
      barrierColor: Palette.scrim,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(color: Palette.gold),
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(
        color: Palette.textMuted,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: const BorderSide(color: Palette.outline),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.feltDeep,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Palette.track,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.md)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Palette.wellStrong,
      side: BorderSide.none,
      shape: rounded,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: rounded),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: rounded,
        foregroundColor: Palette.text,
        side: const BorderSide(color: Palette.textMuted),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: rounded),
    ),
    // Filled wells instead of underlines, so fields read as fields on felt.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.well,
      labelStyle: const TextStyle(color: Palette.textMuted),
      hintStyle: const TextStyle(color: Palette.textFaint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: Palette.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: const BorderSide(color: Palette.gold, width: 2),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Palette.feltDeep),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Palette.feltDeep,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    canvasColor: Palette.feltDeep,
    tabBarTheme: const TabBarThemeData(
      labelColor: Palette.gold,
      unselectedLabelColor: Palette.textMuted,
      indicatorColor: Palette.gold,
      dividerColor: Palette.outline,
    ),
    dividerTheme: const DividerThemeData(color: Palette.outline, space: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Palette.gold,
      linearTrackColor: Palette.track,
      circularTrackColor: Colors.transparent,
    ),
    sliderTheme: const SliderThemeData(inactiveTrackColor: Palette.track),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.feltDeep,
      contentTextStyle: const TextStyle(color: Palette.text),
      actionTextColor: Palette.gold,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Palette.feltDark,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: Palette.outline),
      ),
      textStyle: const TextStyle(color: Palette.text),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: Palette.gold,
      collapsedIconColor: Palette.textMuted,
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}
