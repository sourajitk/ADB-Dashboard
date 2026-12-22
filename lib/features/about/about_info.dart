/// Facts shown on the About page.
abstract final class AboutInfo {
  /// Must match the version in `pubspec.yaml`; a test checks this.
  static const String version = '1.0.5';

  static const String author = 'Sourajit Karmakar';

  static final Uri portfolio = Uri.https('sourajitk.github.io');

  /// Where to send a donation to the author.
  static final Uri donate = Uri.https('paypal.me', '/androbotsdev');

  static final Uri source = Uri.https('github.com', '/sourajitk/ADB-Dashboard');

  /// The author's GitHub profile picture.
  static final Uri picture = Uri.parse(
    'https://avatars.githubusercontent.com/u/45220673'
    '?s=400&u=e6b1d124295771778b9225a5e7239e0a886542b2&v=4',
  );
}
