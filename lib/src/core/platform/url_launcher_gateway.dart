import 'package:url_launcher/url_launcher.dart' as url_launcher;

/// Boundary over opening external links (e.g. URLs inside a Description).
/// Production wires [AppUrlLauncher]; tests wire a fake so no real browser
/// is involved.
abstract interface class UrlLauncherGateway {
  Future<bool> launch(Uri uri);
}

final class AppUrlLauncher implements UrlLauncherGateway {
  const AppUrlLauncher();

  @override
  Future<bool> launch(Uri uri) => url_launcher.launchUrl(
    uri,
    mode: url_launcher.LaunchMode.externalApplication,
  );
}
