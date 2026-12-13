import 'package:url_launcher/url_launcher.dart';

/// Opens a web page outside the app (R27). An interface, so widget tests
/// never start a browser.
abstract interface class LinkOpener {
  /// True when the page was handed to a browser.
  Future<bool> open(Uri uri);
}

/// The device browser through `url_launcher`.
class BrowserLinkOpener implements LinkOpener {
  const BrowserLinkOpener();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      // No browser, or the platform refused: the caller shows a message.
      return false;
    }
  }
}
