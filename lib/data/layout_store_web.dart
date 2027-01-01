import 'package:web/web.dart' as web;

const _key = 'insulinplant.layout';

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
