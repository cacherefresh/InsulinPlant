/// Layout preference storage off the web, where there is no localStorage.
/// Used by `flutter test`, which runs on the Dart VM.
String? readLayout() => null;

void writeLayout(String value) {}

String? readThemeMode() => null;

void writeThemeMode(String value) {}
