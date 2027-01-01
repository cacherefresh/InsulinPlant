import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/publications.dart';
import '../widgets/common.dart';
import '../widgets/publication_markdown.dart';
import '../widgets/safflower_backdrop.dart';

const regulatoryHonesty =
    'Investigational. No FDA-approved plant-made insulin exists. Nothing here '
    'claims safety, efficacy, or a cure.';

/// Lists the publication-style documents, with in-app readers and links to
/// the standalone HTML pages.
class PublicationsPage extends StatelessWidget {
  const PublicationsPage({super.key, this.embedded = false});

  /// True when shown as a tab, which supplies its own app bar and scaffold.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final body = PageBody(children: [
        const Lead(
          headline: 'Technical reviews and protocol outline',
          body: 'Publication-style documents on making human insulin in '
              'safflower seed, prepared for citation. Each one also has a '
              'standalone web page that opens directly.',
        ),
        const _HonestyNote(),
        for (final p in publications) _PublicationCard(p),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Publications index (standalone page)'),
            onPressed: () => launchUrl(siteUri(publicationsIndexPath),
                webOnlyWindowName: '_blank'),
          ),
        ),
    ]);
    if (embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Publications')),
      body: SafflowerBackdrop(child: body),
    );
  }
}

class _HonestyNote extends StatelessWidget {
  const _HonestyNote();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.tertiaryContainer.withValues(alpha: 0.45),
        border: Border(left: BorderSide(color: c.tertiary, width: 5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(regulatoryHonesty, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

class _PublicationCard extends StatelessWidget {
  const _PublicationCard(this.publication);
  final Publication publication;

  @override
  Widget build(BuildContext context) {
    final p = publication;
    return InfoCard(
      icon: p.icon,
      title: p.shortTitle,
      body: p.status,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            icon: const Icon(Icons.chrome_reader_mode_outlined, size: 18),
            label: const Text('Read in app'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => PublicationReaderPage(p)),
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Standalone page'),
            onPressed: () =>
                launchUrl(siteUri(p.htmlPath), webOnlyWindowName: '_blank'),
          ),
        ],
      ),
    );
  }
}

/// Shows one publication's markdown inside the app.
class PublicationReaderPage extends StatelessWidget {
  const PublicationReaderPage(this.publication, {super.key});
  final Publication publication;

  @override
  Widget build(BuildContext context) {
    final p = publication;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.shortTitle),
        actions: [
          IconButton(
            tooltip: 'Open standalone page',
            icon: const Icon(Icons.open_in_new),
            onPressed: () =>
                launchUrl(siteUri(p.htmlPath), webOnlyWindowName: '_blank'),
          ),
        ],
      ),
      body: SafflowerBackdrop(
          child: FutureBuilder<String>(
        future: p.load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Could not load this document: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return PageBody(children: [PublicationMarkdown(snap.data!)]);
        },
      )),
    );
  }
}
