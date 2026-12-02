import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/article.dart';

/// Fetches news from the New York Times RSS feeds.
///
/// No API key, no account and no secret is needed: the RSS feeds are
/// public. The four feeds used by the app are:
/// - Home:     https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml
/// - Trending: https://rss.nytimes.com/services/xml/rss/nyt/MostViewed.xml
/// - Science:  https://rss.nytimes.com/services/xml/rss/nyt/Science.xml
/// - World:    https://rss.nytimes.com/services/xml/rss/nyt/World.xml
class RssService {
  const RssService._();

  /// How long to wait for the feed before giving up.
  static const Duration timeout = Duration(seconds: 15);

  /// Downloads the RSS feed at [feedUrl] and returns its articles.
  ///
  /// Throws an [Exception] with a readable message when the request
  /// fails, times out, or the server answers with a non-200 status,
  /// so the UI can show an error state with a Retry button instead
  /// of spinning forever.
  static Future<List<Article>> fetchArticles(
    String feedUrl, {
    http.Client? client,
  }) async {
    final http.Client httpClient = client ?? http.Client();
    final bool ownsClient = client == null;
    try {
      final http.Response response = await httpClient.get(
        Uri.parse(feedUrl),
        headers: <String, String>{
          'Accept': 'application/rss+xml, application/xml, text/xml',
          'User-Agent': 'breaking_news_app/1.0 (Flutter RSS reader)',
        },
      ).timeout(timeout);
      if (response.statusCode != 200) {
        throw HttpException(
          'News feed answered with HTTP ${response.statusCode}',
          uri: Uri.parse(feedUrl),
        );
      }
      return parseRss(response.body);
    } on TimeoutException {
      throw TimeoutException(
        'The news feed took too long to answer. Please try again.',
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  /// Parses an RSS 2.0 document into a list of [Article]s.
  ///
  /// Pure function (no network), so it can be unit tested with a
  /// fixture. Items with an empty title or link are skipped.
  /// The image is taken from `<media:content url="...">` (namespace
  /// http://search.yahoo.com/mrss/), falling back to
  /// `<media:thumbnail url="...">` and then to `<enclosure url="...">`.
  /// Items without any of those simply get a null [Article.imageUrl].
  static List<Article> parseRss(String xmlString) {
    final XmlDocument document = XmlDocument.parse(xmlString);
    final List<Article> articles = <Article>[];
    for (final XmlElement item in document.findAllElements('item')) {
      final String title = _childText(item, 'title');
      final String link = _childText(item, 'link');
      if (title.isEmpty || link.isEmpty) {
        continue;
      }
      final Uri? linkUri = Uri.tryParse(link);
      if (linkUri == null || !linkUri.isAbsolute) {
        continue;
      }
      articles.add(
        Article(
          title: title,
          description: _childText(item, 'description'),
          link: link,
          imageUrl: _imageUrl(item),
          pubDate: _optionalChildText(item, 'pubDate'),
        ),
      );
    }
    return articles;
  }

  /// Text of the direct child element named [name], trimmed, or
  /// an empty string when the child is missing.
  static String _childText(XmlElement item, String name) {
    return _optionalChildText(item, name) ?? '';
  }

  /// Text of the direct child element named [name], trimmed, or
  /// null when the child is missing or its text is empty.
  static String? _optionalChildText(XmlElement item, String name) {
    for (final XmlNode child in item.children) {
      if (child is XmlElement && child.name.local == name) {
        final String text = child.innerText.trim();
        if (text.isNotEmpty) {
          return text;
        }
        return null;
      }
    }
    return null;
  }

  /// Image URL of an RSS item, or null when the item has no image.
  static String? _imageUrl(XmlElement item) {
    for (final XmlNode child in item.children) {
      if (child is! XmlElement) {
        continue;
      }
      // <media:content url="..."> and <media:thumbnail url="...">
      // live in the "media" namespace; <enclosure url="..."> has
      // no namespace. All three carry the URL in a "url" attribute.
      final bool isMediaImage = child.name.prefix == 'media' &&
          (child.name.local == 'content' || child.name.local == 'thumbnail');
      final bool isEnclosure = child.name.local == 'enclosure';
      if (isMediaImage || isEnclosure) {
        final String? url = child.getAttribute('url')?.trim();
        if (url != null && url.isNotEmpty) {
          return url;
        }
      }
    }
    return null;
  }
}
