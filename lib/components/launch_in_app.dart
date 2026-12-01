import 'package:url_launcher/url_launcher.dart';

/// Opens an article URL inside the app (in-app web view).
///
/// Returns true when the URL was opened, false when it could not
/// be opened (invalid URL, or no app can handle it). Never throws,
/// so a tap on an article can never crash the app.
class LaunchInApp {
  Future<bool> launchInApp(String url) async {
    try {
      final Uri? uri = Uri.tryParse(url);
      if (uri == null || !uri.isAbsolute) {
        return false;
      }
      if (!await canLaunchUrl(uri)) {
        return false;
      }
      return await launchUrl(uri, mode: LaunchMode.inAppWebView);
    } catch (_) {
      return false;
    }
  }
}
