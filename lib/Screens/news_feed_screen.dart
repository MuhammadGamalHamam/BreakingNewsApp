import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/app_bar_title.dart';
import '../components/launch_in_app.dart';
import '../models/article.dart';
import '../services/rss_service.dart';

/// One news tab: downloads one RSS feed and shows its articles.
///
/// Used by all four screens (Home, Trending, Science, World), each
/// with its own feed URL and title. Handles the four states:
/// loading, loaded, empty, and error (with a Retry button).
class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({
    super.key,
    required this.title,
    required this.feedUrl,
  });

  /// Title shown in the app bar, e.g. "Breaking".
  final String title;

  /// Full URL of the RSS feed for this tab.
  final String feedUrl;

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  List<Article>? _articles;
  String? _errorMessage;
  bool _isLoading = true;
  final LaunchInApp _launcher = LaunchInApp();

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final List<Article> articles =
          await RssService.fetchArticles(widget.feedUrl);
      if (!mounted) {
        return;
      }
      setState(() {
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _articles = null;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _openArticle(Article article) async {
    final bool opened = await _launcher.launchInApp(article.link);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the article.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(widget.title),
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.secondary,
        ),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.cloud_off_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Could not load the news.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please check your connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadArticles,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    final List<Article> articles = _articles ?? <Article>[];
    if (articles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No articles available right now.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (BuildContext context, int index) {
        return _ArticleCard(
          article: articles[index],
          onTap: () => _openArticle(articles[index]),
        );
      },
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 16,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: Theme.of(context).primaryColor,
          child: Column(
            children: <Widget>[
              _ArticleImage(imageUrl: article.imageUrl),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  article.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.notoSerif(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: Colors.red[800],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (article.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    article.description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.quicksand(fontSize: 17),
                  ),
                ),
              if (article.description.isNotEmpty) const SizedBox(height: 10),
              if (article.pubDate != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    article.pubDate!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/// Article image, 300 px tall and full width, or a placeholder
/// when the article has no image or the image fails to load.
class _ArticleImage extends StatelessWidget {
  const _ArticleImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    const Widget placeholder = SizedBox(
      height: 300,
      width: double.infinity,
      child: ColoredBox(
        color: Color(0xFFE0E0E0),
        child: Icon(Icons.article_outlined, size: 64, color: Colors.grey),
      ),
    );
    final String? url = imageUrl;
    if (url == null || url.isEmpty) {
      return placeholder;
    }
    return Image.network(
      url,
      height: 300,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        return placeholder;
      },
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? loadingProgress,
      ) {
        if (loadingProgress == null) {
          return child;
        }
        return const SizedBox(
          height: 300,
          width: double.infinity,
          child: ColoredBox(
            color: Color(0xFFE0E0E0),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}
