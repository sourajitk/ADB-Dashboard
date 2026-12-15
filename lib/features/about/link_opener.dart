import 'dart:io';

/// Opens web pages outside the app.
abstract interface class LinkOpener {
  /// Returns false when the page could not be opened.
  Future<bool> open(Uri url);
}

/// Hands a link to the operating system's default browser.
final class SystemLinkOpener implements LinkOpener {
  const SystemLinkOpener();

  @override
  Future<bool> open(Uri url) async {
    // Only web links; other schemes could start arbitrary programs.
    if (url.scheme != 'https') {
      return false;
    }
    final link = url.toString();
    final (program, arguments) = switch (Platform.operatingSystem) {
      'macos' => ('open', [link]),
      'windows' => ('rundll32', ['url.dll,FileProtocolHandler', link]),
      _ => ('xdg-open', [link]),
    };
    try {
      final result = await Process.run(program, arguments);
      return result.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }
}
