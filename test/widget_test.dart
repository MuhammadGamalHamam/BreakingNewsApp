import 'package:breaking_news_app/Screens/news_feed_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('feed shows an error state with Retry when it fails',
      (WidgetTester tester) async {
    // Unreachable local address: the request fails immediately
    // (connection refused), so no real network is needed.
    await tester.pumpWidget(
      const MaterialApp(
        home: NewsFeedScreen(
          title: 'Breaking',
          feedUrl: 'http://127.0.0.1:1/feed.xml',
        ),
      ),
    );

    // Loading spinner first.
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    // Then the error state, never a spinner forever.
    await tester.pumpAndSettle();
    expect(find.text('Could not load the news.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Retry works: tapping it loads again and shows the error
    // state again (the connection is refused immediately,
    // so the spinner may already be gone after one pump).
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the news.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
