// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:anytime/bloc/podcast/podcast_bloc.dart';
import 'package:anytime/core/meditation_catalog.dart';
import 'package:anytime/entities/podcast.dart';
import 'package:anytime/ui/podcast/podcast_details.dart';
import 'package:anytime/ui/themes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sliver_tools/sliver_tools.dart';

/// Displays the fixed meditation catalog as a list of categories.
/// Each category corresponds to a podcast feed from enpleineconscience.ch.
class Discovery extends StatelessWidget {
  const Discovery({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiSliver(
      children: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 28.0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                final feed = MeditationCatalog.feeds[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _CatalogTile(feed: feed),
                );
              },
              childCount: MeditationCatalog.feeds.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _CatalogTile extends StatelessWidget {
  final MeditationFeed feed;

  const _CatalogTile({required this.feed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = Palette.of(context);

    return Material(
      color: palette.tint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.0),
        side: BorderSide(color: palette.line, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  feed.displayName,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 14.0),
              ExcludeSemantics(
                child: SizedBox(
                  width: 64.0,
                  height: 64.0,
                  child: Image.asset(
                    feed.imageAsset,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final podcastBloc = Provider.of<PodcastBloc>(context, listen: false);

    // Look up the local subscription first (works offline).
    // The guid stored in Sembast is the feed URL.
    var podcast = await podcastBloc.podcastService.repository.findPodcastByGuid(feed.feedUrl);

    // Fall back to a network fetch if not yet subscribed.
    podcast ??= Podcast.fromUrl(url: feed.feedUrl);

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'podcastdetails'),
          builder: (context) => PodcastDetails(podcast!, podcastBloc),
        ),
      );
    }
  }


}
