import 'package:flutter/material.dart';

import 'layout_mode.dart';

/// Light, dark, or whatever the reader's device is set to. The choice is kept
/// in the browser between visits, like the layout one.
ThemeMode parseThemeMode(String? saved) => switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

/// The next value when the toggle is tapped: auto, then light, then dark.
ThemeMode nextThemeMode(ThemeMode mode) => switch (mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };

String themeTooltip(ThemeMode mode, bool dark) => switch (mode) {
      ThemeMode.system => 'Theme: automatic (${dark ? 'dark' : 'light'})',
      ThemeMode.light => 'Theme: light',
      ThemeMode.dark => 'Theme: dark',
    };

/// The mode in use. The app listens to this, so changing it repaints the site.
final themeMode = ValueNotifier<ThemeMode>(parseThemeMode(readThemeMode()));

void cycleThemeMode() {
  themeMode.value = nextThemeMode(themeMode.value);
  writeThemeMode(themeMode.value.name);
}
