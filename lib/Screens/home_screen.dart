import 'package:material_ui/material_ui.dart';

import 'news_feed_screen.dart';

/// Home tab: the New York Times Top Stories RSS feed.
///
/// No API key is used anywhere in this app anymore.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String feedUrl =
      'https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml';

  @override
  Widget build(BuildContext context) {
    return const NewsFeedScreen(title: 'Breaking', feedUrl: feedUrl);
  }
}
