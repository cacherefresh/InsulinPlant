import 'package:web/web.dart' as web;

const _key = 'insulinplant.layout';
const _themeKey = 'insulinplant.theme';

/// Reads the saved layout choice. Returns null when nothing is saved, or when
/// storage is unavailable: localStorage throws if the browser blocks cookies,
/// and an uncaught throw here would blank the page.
String? readLayout() {
  try {
    return web.window.localStorage.getItem(_key);
  } catch (_) {
    return null;
  }
}

void writeLayout(String value) {
  try {
    web.window.localStorage.setItem(_key, value);
  } catch (_) {
    // Storage is blocked. The choice still applies until the page reloads.
  }
}

/// The saved light or dark choice, read and written the same careful way.
String? readThemeMode() {
  try {
    return web.window.localStorage.getItem(_themeKey);
  } catch (_) {
    return null;
  }
}

void writeThemeMode(String value) {
  try {
    web.window.localStorage.setItem(_themeKey, value);
  } catch (_) {
    // Storage is blocked. The choice still applies until the page reloads.
  }
}
