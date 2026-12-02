import 'package:material_ui/material_ui.dart';

import 'news_feed_screen.dart';

/// Trending tab: the New York Times Most Popular RSS feed.
///
/// No API key is used anywhere in this app anymore.
class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  static const String feedUrl =
      'https://rss.nytimes.com/services/xml/rss/nyt/MostViewed.xml';

  @override
  Widget build(BuildContext context) {
    return const NewsFeedScreen(title: 'Trending', feedUrl: feedUrl);
  }
}
