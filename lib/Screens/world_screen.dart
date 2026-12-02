import 'package:material_ui/material_ui.dart';

import 'news_feed_screen.dart';

/// World tab: the New York Times World News RSS feed.
///
/// No API key is used anywhere in this app anymore.
class WorldScreen extends StatelessWidget {
  const WorldScreen({super.key});

  static const String feedUrl =
      'https://rss.nytimes.com/services/xml/rss/nyt/World.xml';

  @override
  Widget build(BuildContext context) {
    return const NewsFeedScreen(title: 'World', feedUrl: feedUrl);
  }
}
