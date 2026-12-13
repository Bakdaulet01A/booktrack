import 'package:booktrack/core/links/link_opener.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Platform extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  _Platform(this.answer);

  /// What `launchUrl` does: return a bool or throw.
  final Future<bool> Function() answer;
  final launched = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) {
    launched.add(url);
    return answer();
  }
}

void main() {
  final link = Uri.parse('https://openlibrary.org/works/OL893415W');

  test('opens the link in an external browser', () async {
    final platform = _Platform(() async => true);
    UrlLauncherPlatform.instance = platform;

    expect(await const BrowserLinkOpener().open(link), isTrue);
    expect(platform.launched, [link.toString()]);
  });

  test('the platform says no: false', () async {
    UrlLauncherPlatform.instance = _Platform(() async => false);

    expect(await const BrowserLinkOpener().open(link), isFalse);
  });

  test('the platform throws: false, not a crash', () async {
    UrlLauncherPlatform.instance = _Platform(
      () => throw PlatformException(code: 'ACTIVITY_NOT_FOUND'),
    );

    expect(await const BrowserLinkOpener().open(link), isFalse);
  });
}
