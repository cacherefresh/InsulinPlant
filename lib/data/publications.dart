import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The publication-style documents under docs/publications/, shown in the app
/// and as standalone HTML pages under web/publications/.
class Publication {
  const Publication({
    required this.footerLabel,
    required this.shortTitle,
    required this.status,
    required this.icon,
    required this.asset,
    required this.htmlPath,
  });

  /// Short label used in the footer row.
  final String footerLabel;
  final String shortTitle;
  final String status;
  final IconData icon;

  /// Markdown source, registered as a Flutter asset.
  final String asset;

  /// Standalone, non-SPA HTML page, relative to the site root.
  final String htmlPath;

  Future<String> load([AssetBundle? bundle]) =>
      (bundle ?? rootBundle).loadString(asset);
}

const publicationsIndexPath = 'publications/index.html';

const publications = [
  Publication(
    footerLabel: 'Expression',
    shortTitle: 'Safflower oleosin-fusion expression',
    status: 'Technical Review, Investigational',
    icon: Icons.description_outlined,
    asset: 'docs/publications/safflower_oleosin_expression.md',
    htmlPath: 'publications/safflower-oleosin-expression.html',
  ),
  Publication(
    footerLabel: 'Downstream',
    shortTitle: 'Extraction, purification, and the FDA 351(k) pathway',
    status: 'Technical Review, Investigational',
    icon: Icons.article_outlined,
    asset: 'docs/publications/extraction_purification_fda_351k.md',
    htmlPath: 'publications/extraction-purification-fda-351k.html',
  ),
  Publication(
    footerLabel: 'Protocol',
    shortTitle: 'How It Works: protocol outline',
    status: 'Protocol Outline, Investigational',
    icon: Icons.menu_book_outlined,
    asset: 'docs/publications/how_it_works_protocol.md',
    htmlPath: 'publications/how-it-works.html',
  ),
];

/// Absolute URL of a site file, resolved against the page the app runs on,
/// so it works at the domain root and under a sub-path.
Uri siteUri(String path) => Uri.base.resolve(path);
