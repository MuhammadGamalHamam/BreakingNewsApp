import 'package:breaking_news_app/services/rss_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const String sampleRss = '''
<?xml version="1.0" encoding="UTF-8"?>
<rss xmlns:dc="http://purl.org/dc/elements/1.1/"
     xmlns:media="http://search.yahoo.com/mrss/"
     version="2.0">
  <channel>
    <title>NYT &gt; Top Stories</title>
    <link>https://www.nytimes.com</link>
    <item>
      <title>First story with an image</title>
      <link>https://www.nytimes.com/2026/12/01/first.html</link>
      <description>Summary of the first story.</description>
      <pubDate>Mon, 01 Dec 2026 10:00:00 +0000</pubDate>
      <media:content height="1800" medium="image"
        url="https://static01.nyt.com/images/first.jpg" width="1800" />
    </item>
    <item>
      <title>Second story without an image</title>
      <link>https://www.nytimes.com/2026/12/01/second.html</link>
      <description>Summary of the second story.</description>
      <pubDate>Mon, 01 Dec 2026 09:00:00 +0000</pubDate>
    </item>
    <item>
      <title></title>
      <link>https://www.nytimes.com/2026/12/01/no-title.html</link>
      <description>This item has no title and must be skipped.</description>
    </item>
    <item>
      <title>Story without a link</title>
      <link></link>
      <description>This item has no link and must be skipped.</description>
    </item>
  </channel>
</rss>
''';

void main() {
  group('RssService.parseRss', () {
    test('parses title, link, description, pubDate and image', () {
      final articles = RssService.parseRss(sampleRss);

      // Only the two valid items survive; the title-less and
      // link-less items are skipped.
      expect(articles.length, 2);

      expect(articles[0].title, 'First story with an image');
      expect(articles[0].link, 'https://www.nytimes.com/2026/12/01/first.html');
      expect(articles[0].description, 'Summary of the first story.');
      expect(articles[0].pubDate, 'Mon, 01 Dec 2026 10:00:00 +0000');
      expect(
        articles[0].imageUrl,
        'https://static01.nyt.com/images/first.jpg',
      );
    });

    test('items without an image get a null imageUrl, not a crash', () {
      final articles = RssService.parseRss(sampleRss);

      expect(articles[1].title, 'Second story without an image');
      expect(articles[1].imageUrl, isNull);
    });

    test('empty feed returns an empty list', () {
      const String empty = '<?xml version="1.0"?><rss version="2.0">'
          '<channel><title>Empty</title></channel></rss>';
      expect(RssService.parseRss(empty), isEmpty);
    });
  });

  group('RssService.fetchArticles', () {
    test('returns parsed articles on HTTP 200', () async {
      final client = MockClient((http.Request request) async {
        expect(request.url.toString(), contains('rss.nytimes.com'));
        return http.Response(sampleRss, 200);
      });

      final articles = await RssService.fetchArticles(
        'https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml',
        client: client,
      );
      expect(articles.length, 2);
      expect(articles[0].title, 'First story with an image');
    });

    test('throws on a non-200 response instead of hanging', () async {
      final client = MockClient((http.Request request) async {
        return http.Response('Server error', 500);
      });

      await expectLater(
        RssService.fetchArticles(
          'https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml',
          client: client,
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
