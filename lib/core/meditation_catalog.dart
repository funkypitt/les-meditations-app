// Copyright 2024 En Pleine Conscience. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// A single entry in the meditation catalog.
class MeditationFeed {
  final String feedUrl;
  final String displayName;
  final String imageAsset;
  final bool oldestFirst;

  const MeditationFeed({
    required this.feedUrl,
    required this.displayName,
    required this.imageAsset,
    this.oldestFirst = true,
  });
}

/// Pre-configured catalog of meditation podcast feeds from enpleineconscience.ch.
/// Order matters — this is the display order in the app.
/// Titles are the real RSS channel titles.
class MeditationCatalog {
  static const List<MeditationFeed> feeds = [
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/les-causeries-denpleineconscience-ch',
      displayName: "Les causeries d'enpleineconscience.ch",
      imageAsset: 'assets/images/categories/causeries.png',
      oldestFirst: false,
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/bodyscan',
      displayName: 'Bodyscan',
      imageAsset: 'assets/images/categories/bodyscan.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/assise-respiration',
      displayName: 'Assises centr\u00e9es sur la respiration',
      imageAsset: 'assets/images/categories/respiration.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/etirements',
      displayName: '\u00c9tirements et yoga',
      imageAsset: 'assets/images/categories/etirements.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/assise-plusieurs-objets',
      displayName: 'Assises centr\u00e9es sur plusieurs objets et attention ouverte',
      imageAsset: 'assets/images/categories/attention-ouverte.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/bienveillance',
      displayName: 'Bienveillance et autres beaux sentiments',
      imageAsset: 'assets/images/categories/bienveillance.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/silence',
      displayName: 'Silences avec sons de bols',
      imageAsset: 'assets/images/categories/silence.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/mini-meditations-10',
      displayName: 'Mini-m\u00e9ditations 10+',
      imageAsset: 'assets/images/categories/mini-meditations.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/suites',
      displayName: 'Suites m\u00e9ditatives',
      imageAsset: 'assets/images/categories/suites.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/meditations-40-pour-le-chemin-meditatif',
      displayName: 'M\u00e9ditations 40+ pour le chemin m\u00e9ditatif',
      imageAsset: 'assets/images/categories/chemin-40.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/meditations-10-pour-le-chemin-meditatif',
      displayName: 'M\u00e9ditations 10+ pour le chemin m\u00e9ditatif',
      imageAsset: 'assets/images/categories/chemin-10.png',
    ),
    MeditationFeed(
      feedUrl: 'https://www.enpleineconscience.ch/feed/podcast/theme-de-la-semaine',
      displayName: 'Th\u00e8mes de la semaine pour "le chemin m\u00e9ditatif"',
      imageAsset: 'assets/images/categories/themes-semaine.png',
    ),
  ];

  static String? assetForFeedUrl(String? url) {
    if (url == null) return null;
    for (final feed in feeds) {
      if (feed.feedUrl == url) return feed.imageAsset;
    }
    return null;
  }
}
