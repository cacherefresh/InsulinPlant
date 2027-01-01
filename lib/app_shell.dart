import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import 'data/theme_mode.dart';
import 'data/contact.dart';
import 'data/layout_mode.dart';
import 'pages/about_page.dart';
import 'pages/emerging_page.dart';
import 'pages/farm_size_page.dart';
import 'pages/home_page.dart';
import 'pages/contact_page.dart';
import 'pages/patent_page.dart';
import 'pages/pitch_page.dart';
import 'pages/publications_page.dart';
import 'pages/sites_page.dart';
import 'theme.dart';
import 'widgets/safflower_backdrop.dart';
import 'widgets/common.dart';
import 'widgets/how_it_works_panel.dart';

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
  _Tab('Patent', 'The patent & IP', Icons.gavel_outlined, Icons.gavel, PatentPage()),
  _Tab('Farm', 'How much land?', Icons.agriculture_outlined, Icons.agriculture,
      FarmSizePage()),
  _Tab('Sites', 'Facilities that exist', Icons.factory_outlined, Icons.factory, SitesPage()),
  _Tab('Emerging', 'Other routes I follow', Icons.science_outlined, Icons.science,
      EmergingPage()),
  // Two words, so a narrow phone wraps it between them rather than mid-word.
  _Tab('Scientific Publications', 'Scientific publications',
      Icons.library_books_outlined, Icons.library_books,
      PublicationsPage(embedded: true)),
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
    var i = _tabs.indexWhere((t) => t.label.toLowerCase().startsWith(want));
    // Falling back to a word inside the label keeps `?tab=publications`
    // working now that the tab is called "Scientific Publications".
    if (i < 0) i = _tabs.indexWhere((t) => t.label.toLowerCase().contains(want));
    return i < 0 ? 0 : i;
  }();

  LayoutMode _layout = parseLayout(readLayout());

  @override
  void initState() {
    super.initState();
    // The deck is no longer a tab, so `?tab=pitch` opens it as a page.
    if (Uri.base.queryParameters['tab']?.toLowerCase().startsWith('pitch') ??
        false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PitchDeckPage()),
        );
      });
    }
  }

  void _cycleLayout() {
    final next = nextLayout(_layout);
    setState(() => _layout = next);
    writeLayout(next.name);
  }

  @override
  Widget build(BuildContext context) {
    final tab = _tabs[_index];
    final palette = Palette.of(context);
    final fundingGold = palette.gold;
    final width = MediaQuery.sizeOf(context).width;
    final wide = isWide(_layout, width);
    // Seven destinations on a phone leave about 51px each. At the default
    // label size "Publications" and "Emerging" wrap mid-word, so the labels
    // are set smaller and tighter below this width, and left alone above it.
    final tightLabels = width < 480;
    // The panel slides out from the left, and only on the home tab in the
    // narrow layout. A non-null drawer is also what puts the button in the app
    // bar and enables the edge swipe.
    final showDrawer = !wide && _index == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(tab.title),
        actions: [
          IconButton(
            tooltip: themeTooltip(themeMode.value, palette.isDark),
            // Same idea as the layout toggle beside it: the icon shows what
            // is in use, and "auto" under it says the device chose.
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                    palette.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    size: 20),
                Text(
                  themeMode.value == ThemeMode.system ? 'auto' : '',
                  style: const TextStyle(
                      fontFamily: Tone.mono,
                      fontSize: 8,
                      height: 1.2,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            onPressed: cycleThemeMode,
          ),
          IconButton(
            tooltip: layoutTooltip(_layout, wide),
            // The icon alone cannot tell automatic-desktop from chosen
            // desktop, so "auto" sits under it while the choice is automatic.
            icon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(wide ? Icons.desktop_windows_outlined : Icons.phone_iphone,
                    size: 20),
                Text(
                  _layout == LayoutMode.auto ? 'auto' : '',
                  style: const TextStyle(
                      fontFamily: Tone.mono,
                      fontSize: 8,
                      height: 1.2,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            onPressed: _cycleLayout,
          ),
          IconButton(
            tooltip: 'About me',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutPage()),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 8, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Tone.tint(fundingGold, 0.08),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Tone.tint(fundingGold, 0.45)),
                      boxShadow: [
                        BoxShadow(
                          color: Tone.tint(fundingGold, 0.18),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Text(
                      'I Need Funding!',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: fundingGold,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconTextButton(
                  icon: Icons.mail_outline,
                  label: 'contact',
                  tooltip: 'Contact',
                  colour: fundingGold,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ContactPage()),
                  ),
                ),
                const SizedBox(width: 8),
                IconTextButton(
                  icon: Icons.local_cafe_outlined,
                  label: 'coffee',
                  tooltip: 'Buy me a coffee',
                  colour: fundingGold,
                  onPressed: () => launchUrl(Uri.parse(buyMeACoffeeUrl),
                      webOnlyWindowName: '_blank'),
                ),
              ],
            ),
          ),
        ),
      ),
      drawer: showDrawer
          ? Drawer(
              child: SafeArea(
                child: Builder(
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: HowItWorksPanel(
                      onNavigate: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            )
          : null,
      body: SafflowerBackdrop(
        child: IndexedStack(
          index: _index,
          children: [
            for (final t in _tabs)
              t.page is HomePage ? HomePage(wide: wide) : t.page,
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        // Start from the site theme: a bare NavigationBarThemeData here would
        // replace it and lose the bar's colours.
        data: Theme.of(context).navigationBarTheme.copyWith(
              labelTextStyle: tightLabels
                  ? WidgetStateProperty.resolveWith(
                      (states) => navLabel(
                        palette,
                        selected: states.contains(WidgetState.selected),
                        tight: true,
                      ),
                    )
                  : null,
            ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.line)),
          ),
          child: NavigationBar(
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
        ),
      ),
    );
  }
}
