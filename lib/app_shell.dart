import 'package:flutter/material.dart';

import 'pages/about_page.dart';
import 'pages/emerging_page.dart';
import 'pages/farm_size_page.dart';
import 'pages/home_page.dart';
import 'pages/patent_page.dart';
import 'pages/pitch_page.dart';
import 'pages/sites_page.dart';
import 'widgets/mission_statement_dialog.dart';

class _Tab {
  const _Tab(this.label, this.title, this.icon, this.selectedIcon, this.page);
  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

const _tabs = [
  _Tab('Home', 'Insulin from a plant', Icons.home_outlined, Icons.home, HomePage()),
  _Tab('Pitch', 'Pitch deck', Icons.slideshow_outlined, Icons.slideshow, PitchPage()),
  _Tab('Patent', 'The patent & IP', Icons.gavel_outlined, Icons.gavel, PatentPage()),
  _Tab('Farm', 'How much land?', Icons.agriculture_outlined, Icons.agriculture,
      FarmSizePage()),
  _Tab('Sites', 'Facilities that exist', Icons.factory_outlined, Icons.factory, SitesPage()),
  _Tab('Emerging', 'Other routes I follow', Icons.science_outlined, Icons.science,
      EmergingPage()),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // `?tab=farm` (or patent, sites, emerging) opens straight to that tab, so a
  // link can point at one section.
  int _index = () {
    final want = Uri.base.queryParameters['tab']?.toLowerCase();
    if (want == null) return 0;
    final i = _tabs.indexWhere((t) => t.label.toLowerCase().startsWith(want));
    return i < 0 ? 0 : i;
  }();

  final _missionButtonFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // `?mission=1` opens the Mission Statement pane after the first frame.
    final want = Uri.base.queryParameters['mission']?.toLowerCase();
    if (want == '1' || want == 'true' || want == 'yes') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openMission();
      });
    }
  }

  @override
  void dispose() {
    _missionButtonFocus.dispose();
    super.dispose();
  }

  Future<void> _openMission() async {
    await showMissionStatementDialog(context);
    if (mounted) {
      _missionButtonFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tabs[_index];
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: SizedBox(
          width: double.infinity,
          height: kToolbarHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 400;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 12,
                    right: constraints.maxWidth / 2 + 8,
                    child: Text(
                      tab.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).appBarTheme.titleTextStyle ??
                          Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  _MissionStatementButton(
                    compact: narrow,
                    focusNode: _missionButtonFocus,
                    onPressed: _openMission,
                  ),
                  Positioned(
                    right: 4,
                    child: IconButton(
                      tooltip: 'About me',
                      icon: const Icon(Icons.person_outline),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AboutPage(),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: IndexedStack(index: _index, children: [for (final t in _tabs) t.page]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
            ),
        ],
      ),
    );
  }
}

/// Centered app-bar control. On narrow screens the visible label shortens to
/// "Mission" so it still fits at 360px; the tooltip stays "Mission Statement".
class _MissionStatementButton extends StatelessWidget {
  const _MissionStatementButton({
    required this.compact,
    required this.focusNode,
    required this.onPressed,
  });

  final bool compact;
  final FocusNode focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = compact ? 'Mission' : 'Mission Statement';
    return Semantics(
      button: true,
      label: 'Mission Statement',
      child: Tooltip(
        message: 'Mission Statement',
        child: TextButton(
          focusNode: focusNode,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            tapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
