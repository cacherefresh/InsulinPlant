import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'data/theme_mode.dart';
import 'theme.dart';

void main() => runApp(const InsulinPlantApp());

class InsulinPlantApp extends StatelessWidget {
  const InsulinPlantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Insulin Plant',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Palette.light),
        darkTheme: buildTheme(Palette.dark),
        themeMode: mode,
        home: const AppShell(),
      ),
    );
  }
}
