# News_App (Breaking News)

A Flutter news app with four tabs — Home, Trending, Science and World —
that reads the public **New York Times RSS feeds**. No API key, no
account and no secret is needed.

## How it works

Each tab downloads one RSS feed and shows its articles (title, summary,
image, publication date). Tapping an article opens it in an in-app
web view.

| Tab      | RSS feed |
|----------|----------|
| Home     | `https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml` |
| Trending | `https://rss.nytimes.com/services/xml/rss/nyt/MostViewed.xml` |
| Science  | `https://rss.nytimes.com/services/xml/rss/nyt/Science.xml` |
| World    | `https://rss.nytimes.com/services/xml/rss/nyt/World.xml` |

Articles without an image show a placeholder instead of crashing,
and a failed download shows an error message with a **Retry** button
instead of spinning forever.

## Getting started

Requirements: Flutter 3.24+ (Dart 3.4+), Android SDK for Android builds.

```sh
flutter pub get
flutter run
```

Run the tests:

```sh
flutter test
flutter analyze
```

Build a debug APK:

```sh
flutter build apk --debug
```
