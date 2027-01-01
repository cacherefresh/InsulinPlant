export 'layout_store_stub.dart' if (dart.library.js_interop) 'layout_store_web.dart';

/// Which layout the app uses. `auto` follows the window width; the other two
/// are the reader's own choice, kept in the browser between visits.
enum LayoutMode { auto, mobile, desktop }

/// At or above this width, `auto` means the desktop layout.
const layoutBreakpoint = 900.0;

LayoutMode parseLayout(String? saved) => switch (saved) {
      'mobile' => LayoutMode.mobile,
      'desktop' => LayoutMode.desktop,
      _ => LayoutMode.auto,
    };

/// The next value when the toggle is tapped: auto, then mobile, then desktop.
LayoutMode nextLayout(LayoutMode mode) => switch (mode) {
      LayoutMode.auto => LayoutMode.mobile,
      LayoutMode.mobile => LayoutMode.desktop,
      LayoutMode.desktop => LayoutMode.auto,
    };

/// True when the wide layout should be used, given the chosen mode and the
/// current window width.
bool isWide(LayoutMode mode, double width) => switch (mode) {
      LayoutMode.auto => width >= layoutBreakpoint,
      LayoutMode.mobile => false,
      LayoutMode.desktop => true,
    };

String layoutTooltip(LayoutMode mode, bool wide) => switch (mode) {
      LayoutMode.auto => 'Layout: automatic (${wide ? 'desktop' : 'mobile'})',
      LayoutMode.mobile => 'Layout: mobile',
      LayoutMode.desktop => 'Layout: desktop',
    };
