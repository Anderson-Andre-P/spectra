import 'package:url_launcher/url_launcher.dart';

/// Opens things outside the app. Both methods return `false` when nothing
/// could handle the link (they never throw); the caller shows a message.
abstract interface class ExternalLinks {
  Future<bool> email(String to, {String? subject});
  Future<bool> open(Uri uri);
}

/// Starts [uri] in another app.
typedef LaunchUri = Future<bool> Function(Uri uri);

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

class UrlLauncherLinks implements ExternalLinks {
  UrlLauncherLinks({LaunchUri? launch}) : _launch = launch ?? _launchExternally;

  final LaunchUri _launch;

  @override
  Future<bool> email(String to, {String? subject}) {
    // Built by hand: Uri.queryParameters would encode a space as "+", which
    // mail apps show literally.
    final query = subject == null
        ? ''
        : '?subject=${Uri.encodeComponent(subject)}';
    return open(Uri.parse('mailto:$to$query'));
  }

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await _launch(uri);
    } on Object {
      return false;
    }
  }
}
