import 'package:flutter/material.dart';

import 'widgets/crystal.dart';

/// The site's look: panels with hairline borders on a plain page, one green
/// for anything that can be pressed, and gold kept for the funding ask. It
/// comes in a dark and a light version with the same shapes.
///
/// Every colour a page needs comes from the [Palette] in use or from the
/// [ColorScheme] built from it, so a page never picks its own.
class Palette {
  const Palette({
    required this.brightness,
    required this.page,
    required this.bar,
    required this.panel,
    required this.raised,
    required this.field,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.textSoft,
    required this.textFaint,
    required this.accent,
    required this.onAccent,
    required this.accentWash,
    required this.onAccentWash,
    required this.coral,
    required this.coralWash,
    required this.onCoralWash,
    required this.gold,
    required this.error,
    required this.errorWash,
    required this.onErrorWash,
  });

  final Brightness brightness;

  /// The page itself.
  final Color page;

  /// Bars and the slide-out panel.
  final Color bar;

  /// Cards.
  final Color panel;

  /// A panel resting on a panel: table headers, open menus.
  final Color raised;

  /// Text fields.
  final Color field;

  /// Hairline borders, mostly transparent so they sit on any panel.
  final Color line;
  final Color lineStrong;

  final Color text;
  final Color textSoft;
  final Color textFaint;

  /// The green of the plant. Links, buttons, icons, the selected tab.
  final Color accent;
  final Color onAccent;

  /// A panel washed with the accent, and the text that goes on it.
  final Color accentWash;
  final Color onAccentWash;

  /// Estimates and cautions.
  final Color coral;
  final Color coralWash;
  final Color onCoralWash;

  /// The funding ask, and nothing else.
  final Color gold;

  final Color error;
  final Color errorWash;
  final Color onErrorWash;

  bool get isDark => brightness == Brightness.dark;

  /// The contact form's Submit button after a successful send. A plain,
  /// solid orange, drawn over the crystal so it stays orange while disabled.
  Color get submitted =>
      isDark ? const Color(0xFFFF9F43) : const Color(0xFFAE4F00);

  /// Dark text on the bright dark-theme orange; white text on the deeper
  /// light-theme orange. Both pairs exceed 4.5:1 contrast.
  Color get onSubmitted =>
      isDark ? const Color(0xFF241200) : const Color(0xFFFFFFFF);

  static const dark = Palette(
    brightness: Brightness.dark,
    page: Color(0xFF0A0A12),
    bar: Color(0xFF12121B),
    panel: Color(0xFF12121F),
    raised: Color(0xFF1C1C28),
    field: Color(0xFF10111B),
    line: Color(0x24FFFFFF),
    lineStrong: Color(0x40FFFFFF),
    text: Color(0xFFF3EEF0),
    textSoft: Color(0xFFC8C8E0),
    textFaint: Color(0xFF8888A8),
    accent: Color(0xFF7EE787),
    onAccent: Color(0xFF06140A),
    accentWash: Color(0xFF13261C),
    onAccentWash: Color(0xFFC9F7CD),
    coral: Color(0xFFE07856),
    coralWash: Color(0xFF2B1B18),
    onCoralWash: Color(0xFFF2B5A2),
    gold: Color(0xFFFFD700),
    error: Color(0xFFFF6B6B),
    errorWash: Color(0xFF3A1416),
    onErrorWash: Color(0xFFFFB4B4),
  );

  /// Warm paper and dark ink. The green and gold are deepened so they still
  /// read as text on a pale page.
  static const light = Palette(
    brightness: Brightness.light,
    page: Color(0xFFF4F1EB),
    bar: Color(0xFFFAF8F2),
    panel: Color(0xFFFFFFFF),
    raised: Color(0xFFEFEBE3),
    field: Color(0xFFFFFFFF),
    line: Color(0x2429232F),
    lineStrong: Color(0x5029232F),
    text: Color(0xFF29232F),
    textSoft: Color(0xFF4A4453),
    textFaint: Color(0xFF6E6877),
    accent: Color(0xFF1B7F45),
    onAccent: Color(0xFFFFFFFF),
    accentWash: Color(0xFFDDF3E2),
    onAccentWash: Color(0xFF0F3D21),
    coral: Color(0xFFB4532F),
    coralWash: Color(0xFFF7E2DA),
    onCoralWash: Color(0xFF7A3016),
    gold: Color(0xFF9A6B00),
    error: Color(0xFFC62828),
    errorWash: Color(0xFFFBE0E0),
    onErrorWash: Color(0xFF7A1010),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  ColorScheme get scheme => ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: onAccent,
        primaryContainer: accentWash,
        onPrimaryContainer: onAccentWash,
        secondary: textSoft,
        onSecondary: page,
        secondaryContainer: raised,
        onSecondaryContainer: textSoft,
        tertiary: coral,
        onTertiary: page,
        tertiaryContainer: coralWash,
        onTertiaryContainer: onCoralWash,
        error: error,
        onError: page,
        errorContainer: errorWash,
        onErrorContainer: onErrorWash,
        surface: page,
        onSurface: text,
        onSurfaceVariant: textSoft,
        surfaceContainerLowest: page,
        surfaceContainerLow: panel,
        surfaceContainer: panel,
        surfaceContainerHigh: raised,
        surfaceContainerHighest: raised,
        outline: textFaint,
        outlineVariant: line,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: text,
        onInverseSurface: page,
        inversePrimary: accent,
        surfaceTint: Colors.transparent,
      );
}

/// Things about the look that do not change with the palette.
abstract final class Tone {
  /// Labels that should read as data rather than prose: tags, dates, counters.
  static const mono = 'JetBrains Mono';
  static const sans = 'Exo 2';

  /// [color] at [alpha], for tinted fills and borders.
  static Color tint(Color color, double alpha) => color.withValues(alpha: alpha);
}

TextTheme _text(TextTheme base, Palette p) {
  TextStyle? tight(TextStyle? s, FontWeight w) =>
      s?.copyWith(fontWeight: w, letterSpacing: -0.3, height: 1.2);
  TextStyle? prose(TextStyle? s) =>
      s?.copyWith(height: 1.6, color: p.textSoft);
  return base.copyWith(
    headlineMedium: tight(base.headlineMedium, FontWeight.w800),
    headlineSmall: tight(base.headlineSmall, FontWeight.w700),
    titleLarge: tight(base.titleLarge, FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: prose(base.bodyLarge),
    bodyMedium: prose(base.bodyMedium),
    bodySmall: prose(base.bodySmall)?.copyWith(color: p.textFaint),
  );
}

/// The site theme in the given palette.
ThemeData buildTheme(Palette p) {
  final base = ThemeData(
    colorScheme: p.scheme,
    useMaterial3: true,
    fontFamily: Tone.sans,
    scaffoldBackgroundColor: p.page,
  );
  final text = _text(base.textTheme, p);
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  const label = TextStyle(
    fontFamily: Tone.sans,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );

  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: text,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: p.line, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bar,
      foregroundColor: p.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // The sizes in a ThemeData's text theme are filled in later, per
      // page, so a style taken from it here needs its size spelled out.
      titleTextStyle: text.titleLarge?.copyWith(
        color: p.text,
        fontSize: 20,
      ),
      shape: Border(bottom: BorderSide(color: p.line)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      // Not quite opaque, so the backdrop shows through as a ghost.
      color: Tone.tint(p.panel, 0.86),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.line),
      ),
      margin: EdgeInsets.zero,
    ),
    // The loud button: solid green crystal. The one thing on a page to press.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.disabled) ? p.textFaint : p.onAccent,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(rounded),
        textStyle: const WidgetStatePropertyAll(label),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
        backgroundBuilder: (context, states, child) =>
            _crystal(context, states, child, solid: true),
      ),
    ),
    // The quiet button: clear glass with a green rim.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStatePropertyAll(p.text),
        iconColor: WidgetStatePropertyAll(p.accent),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(rounded),
        textStyle: const WidgetStatePropertyAll(label),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
        backgroundBuilder: (context, states, child) =>
            _crystal(context, states, child, solid: false),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        shape: rounded,
        textStyle: label,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: p.textSoft),
    ),
    // Source links.
    chipTheme: ChipThemeData(
      backgroundColor: Tone.tint(p.accent, 0.07),
      side: BorderSide(color: Tone.tint(p.accent, 0.24)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: text.labelSmall?.copyWith(color: p.text, fontSize: 11),
      iconTheme: IconThemeData(color: p.accent, size: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.field,
      border: field(p.lineStrong),
      enabledBorder: field(p.lineStrong),
      focusedBorder: field(p.accent, 1.5),
      errorBorder: field(p.error),
      focusedErrorBorder: field(p.error, 1.5),
      labelStyle: TextStyle(color: p.textFaint),
      floatingLabelStyle: TextStyle(color: p.accent),
      helperStyle: TextStyle(color: p.textFaint),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.bar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Tone.tint(p.accent, 0.12),
      indicatorShape: StadiumBorder(
        side: BorderSide(color: Tone.tint(p.accent, 0.40)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? p.accent : p.textFaint,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => navLabel(p, selected: s.contains(WidgetState.selected)),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: p.bar,
      surfaceTintColor: Colors.transparent,
      shape: Border(right: BorderSide(color: p.line)),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: p.accent,
      collapsedIconColor: p.textSoft,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.lineStrong),
      ),
      textStyle: TextStyle(color: p.text, fontSize: 12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Tone.tint(p.textFaint, 0.40)),
    ),
  );
}

/// A tab label. [tight] is the phone size, where six tabs share 360px.
TextStyle navLabel(Palette p, {required bool selected, bool tight = false}) => TextStyle(
  fontFamily: Tone.sans,
  fontSize: tight ? 9 : 12,
  letterSpacing: tight ? -0.4 : 0.1,
  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
  color: selected ? p.text : p.textFaint,
);

/// The outline of a panel that should stand out: a green hairline and a soft
/// green glow, as on the "What we do" box.
BoxDecoration glowBox({required Color color, double radius = 18}) =>
    BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: Tone.tint(color, 0.16),
          blurRadius: 28,
          spreadRadius: -4,
        ),
      ],
    );

Widget _crystal(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child, {
  required bool solid,
}) =>
    Crystal(
      color: Theme.of(context).colorScheme.primary,
      solid: solid,
      enabled: !states.contains(WidgetState.disabled),
      hot: states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused),
      down: states.contains(WidgetState.pressed),
      child: child,
    );
