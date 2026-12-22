import 'package:flutter/material.dart';

import '../data/publications.dart';
import '../pages/publications_page.dart';

/// One row at the bottom of the app, above the tab bar, with the two
/// technical reviews and the Protocol (How It Works) outline.
class PublicationsFooter extends StatelessWidget {
  const PublicationsFooter({super.key});

  void _open(BuildContext context, Publication p) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PublicationReaderPage(p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Material(
      color: c.surfaceContainerLow,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.outlineVariant)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Tooltip(
              message: 'Publications',
              child: Semantics(
                button: true,
                label: 'Publications',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PublicationsPage()),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.library_books_outlined, size: 18, color: c.primary),
                          Text('All',
                              style: t.labelSmall?.copyWith(
                                  color: c.primary, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            for (final p in publications)
              Expanded(
                child: Tooltip(
                  message: '${p.shortTitle} (${p.status})',
                  child: Semantics(
                    button: true,
                    label: '${p.footerLabel}: ${p.shortTitle}',
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _open(context, p),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(p.icon, size: 18, color: c.onSurfaceVariant),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(p.footerLabel,
                                  maxLines: 1,
                                  style: t.labelSmall
                                      ?.copyWith(color: c.onSurfaceVariant)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
