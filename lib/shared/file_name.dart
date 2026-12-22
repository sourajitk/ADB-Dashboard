/// The last part of a path on this computer, whichever separator it uses.
String fileName(String path) => path.split(RegExp(r'[/\\]')).last;
