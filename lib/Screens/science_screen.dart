import 'package:material_ui/material_ui.dart';

import 'news_feed_screen.dart';

/// Science tab: the New York Times Science RSS feed.
///
/// No API key is used anywhere in this app anymore.
class ScienceScreen extends StatelessWidget {
  const ScienceScreen({super.key});

  static const String feedUrl =
      'https://rss.nytimes.com/services/xml/rss/nyt/Science.xml';

  @override
  Widget build(BuildContext context) {
    return const NewsFeedScreen(title: 'Science', feedUrl: feedUrl);
  }
}
