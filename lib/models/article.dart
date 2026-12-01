/// A single news article from an RSS feed.
///
/// The image is nullable on purpose: some RSS items have no
/// `<media:content>` element, and the UI must show a placeholder
/// instead of crashing in that case.
class Article {
  const Article({
    required this.title,
    required this.description,
    required this.link,
    this.imageUrl,
    this.pubDate,
  });

  /// Headline of the article. Never empty (items without a title
  /// are skipped while parsing).
  final String title;

  /// Short summary from the RSS `<description>` element.
  /// May be empty when the feed does not provide one.
  final String description;

  /// URL of the full article. Never empty (items without a link
  /// are skipped while parsing).
  final String link;

  /// URL of the article image, or null when the item has no image.
  final String? imageUrl;

  /// Publication date exactly as written in the RSS `<pubDate>`
  /// element, or null when the feed does not provide one.
  final String? pubDate;
}
