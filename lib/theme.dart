import 'package:flutter/material.dart';

import 'widgets/crystal.dart';

/// The site's look: a near-black page, panels one step lighter with hairline
/// borders, one bright green for anything that can be pressed, and gold kept
/// for the funding ask.
///
/// Every colour a page needs comes from here or from the [ColorScheme] built
/// below, so a page never picks its own.
abstract final class Tone {
  /// The page itself.
  static const page = Color(0xFF0A0A12);

  /// Bars and the slide-out panel.
  static const bar = Color(0xFF12121B);

  /// Cards.
  static const panel = Color(0xFF12121F);

  /// A panel resting on a panel: table headers, open menus.
  static const raised = Color(0xFF1C1C28);

  /// Text fields.
  static const field = Color(0xFF10111B);

  /// Hairline borders. White, mostly transparent, so they sit on any panel.
  static const line = Color(0x24FFFFFF);
  static const lineStrong = Color(0x40FFFFFF);

  static const text = Color(0xFFF3EEF0);
  static const textSoft = Color(0xFFC8C8E0);
  static const textFaint = Color(0xFF8888A8);

  /// The green of the plant. Links, buttons, icons, the selected tab.
  static const accent = Color(0xFF7EE787);
  static const onAccent = Color(0xFF06140A);

  /// Estimates and cautions.
  static const coral = Color(0xFFE07856);

  /// The funding ask, and nothing else.
  static const gold = Color(0xFFFFD700);

  /// Labels that should read as data rather than prose: tags, dates, counters.
  static const mono = 'JetBrains Mono';
  static const sans = 'Exo 2';

  /// [color] at [alpha], for tinted fills and borders.
  static Color tint(Color color, double alpha) =>
      color.withValues(alpha: alpha);
}

const _scheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Tone.accent,
  onPrimary: Tone.onAccent,
  primaryContainer: Color(0xFF13261C),
  onPrimaryContainer: Color(0xFFC9F7CD),
  secondary: Color(0xFFC7BDCE),
  onSecondary: Tone.page,
  secondaryContainer: Tone.raised,
  onSecondaryContainer: Color(0xFFD4CFDB),
  tertiary: Tone.coral,
  onTertiary: Tone.page,
  tertiaryContainer: Color(0xFF2B1B18),
  onTertiaryContainer: Color(0xFFF2B5A2),
  error: Color(0xFFFF6B6B),
  onError: Color(0xFF1A0506),
  errorContainer: Color(0xFF3A1416),
  onErrorContainer: Color(0xFFFFB4B4),
  surface: Tone.page,
  onSurface: Tone.text,
  onSurfaceVariant: Tone.textSoft,
  surfaceContainerLowest: Color(0xFF07070D),
  surfaceContainerLow: Tone.panel,
  surfaceContainer: Color(0xFF161624),
  surfaceContainerHigh: Tone.raised,
  surfaceContainerHighest: Color(0xFF242433),
  outline: Tone.textFaint,
  outlineVariant: Tone.line,
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: Tone.text,
  onInverseSurface: Tone.page,
  inversePrimary: Color(0xFF2E7D4F),
  surfaceTint: Colors.transparent,
);

TextTheme _text(TextTheme base) {
  TextStyle? tight(TextStyle? s, FontWeight w) =>
      s?.copyWith(fontWeight: w, letterSpacing: -0.3, height: 1.2);
  TextStyle? prose(TextStyle? s) =>
      s?.copyWith(height: 1.6, color: Tone.textSoft);
  return base.copyWith(
    headlineMedium: tight(base.headlineMedium, FontWeight.w800),
    headlineSmall: tight(base.headlineSmall, FontWeight.w700),
    titleLarge: tight(base.titleLarge, FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: prose(base.bodyLarge),
    bodyMedium: prose(base.bodyMedium),
    bodySmall: prose(base.bodySmall)?.copyWith(color: Tone.textFaint),
  );
}

/// The one theme the site uses. It is dark whatever the reader's device says,
/// because the look depends on it.
ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: _scheme,
    useMaterial3: true,
    fontFamily: Tone.sans,
    scaffoldBackgroundColor: Tone.page,
  );
  final text = _text(base.textTheme);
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
    dividerTheme: const DividerThemeData(color: Tone.line, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: Tone.bar,
      foregroundColor: Tone.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // The sizes in a ThemeData's text theme are filled in later, per
      // page, so a style taken from it here needs its size spelled out.
      titleTextStyle: text.titleLarge?.copyWith(
        color: Tone.text,
        fontSize: 20,
      ),
      shape: const Border(bottom: BorderSide(color: Tone.line)),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      // Not quite opaque, so the backdrop shows through as a ghost.
      color: Tone.tint(Tone.panel, 0.86),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Tone.line),
      ),
      margin: EdgeInsets.zero,
    ),
    // The loud button: solid green crystal. The one thing on a page to press.
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.disabled) ? Tone.textFaint : Tone.onAccent,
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
            _crystal(states, child, solid: true),
      ),
    ),
    // The quiet button: clear glass with a green rim.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: const WidgetStatePropertyAll(Tone.text),
        iconColor: const WidgetStatePropertyAll(Tone.accent),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(rounded),
        textStyle: const WidgetStatePropertyAll(label),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
        backgroundBuilder: (context, states, child) =>
            _crystal(states, child, solid: false),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Tone.accent,
        shape: rounded,
        textStyle: label,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Tone.textSoft),
    ),
    // Source links.
    chipTheme: ChipThemeData(
      backgroundColor: Tone.tint(Tone.accent, 0.07),
      side: BorderSide(color: Tone.tint(Tone.accent, 0.24)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: text.labelSmall?.copyWith(color: Tone.text, fontSize: 11),
      iconTheme: const IconThemeData(color: Tone.accent, size: 16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Tone.field,
      border: field(Tone.lineStrong),
      enabledBorder: field(Tone.lineStrong),
      focusedBorder: field(Tone.accent, 1.5),
      errorBorder: field(_scheme.error),
      focusedErrorBorder: field(_scheme.error, 1.5),
      labelStyle: const TextStyle(color: Tone.textFaint),
      floatingLabelStyle: const TextStyle(color: Tone.accent),
      helperStyle: const TextStyle(color: Tone.textFaint),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Tone.bar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Tone.tint(Tone.accent, 0.12),
      indicatorShape: StadiumBorder(
        side: BorderSide(color: Tone.tint(Tone.accent, 0.40)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? Tone.accent : Tone.textFaint,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => navLabel(selected: s.contains(WidgetState.selected)),
      ),
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Tone.bar,
      surfaceTintColor: Colors.transparent,
      shape: Border(right: BorderSide(color: Tone.line)),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: Tone.accent,
      collapsedIconColor: Tone.textSoft,
      shape: Border(),
      collapsedShape: Border(),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Tone.raised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Tone.lineStrong),
      ),
      textStyle: const TextStyle(color: Tone.text, fontSize: 12),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Tone.accent),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(Tone.tint(Colors.white, 0.18)),
    ),
  );
}

/// A tab label. [tight] is the phone size, where six tabs share 360px.
TextStyle navLabel({required bool selected, bool tight = false}) => TextStyle(
  fontFamily: Tone.sans,
  fontSize: tight ? 9 : 12,
  letterSpacing: tight ? -0.4 : 0.1,
  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
  color: selected ? Tone.text : Tone.textFaint,
);

/// The outline of a panel that should stand out: a green hairline and a soft
/// green glow, as on the "What we do" box.
BoxDecoration glowBox({Color color = Tone.accent, double radius = 18}) =>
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

Widget _crystal(Set<WidgetState> states, Widget? child, {required bool solid}) =>
    Crystal(
      color: Tone.accent,
      solid: solid,
      enabled: !states.contains(WidgetState.disabled),
      hot: states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused),
      down: states.contains(WidgetState.pressed),
      child: child,
    );
