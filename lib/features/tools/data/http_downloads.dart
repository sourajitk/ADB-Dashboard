import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../domain/tool.dart';

const Duration _connectTimeout = Duration(seconds: 15);
const Duration _idleTimeout = Duration(seconds: 30);
const int _maxTextBytes = 5 * 1024 * 1024;

/// Name sent to servers. It says what the program is, and nothing about who
/// runs it.
const String _userAgent = 'ADB-Dashboard';

/// Opens [url], which must be https, and follows redirects only to https.
/// Certificates are checked as usual; there is no way around that here.
Future<HttpClientResponse> _open(HttpClient client, Uri url) async {
  if (url.scheme != 'https') {
    throw ToolException(ToolFailure.network, 'Not https: $url');
  }
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
  request.followRedirects = true;
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    await response.drain<void>();
    throw ToolException(ToolFailure.network, 'HTTP ${response.statusCode}');
  }
  if (response.redirects.any((hop) => hop.location.scheme != 'https')) {
    await response.drain<void>();
    throw const ToolException(ToolFailure.network, 'Redirected to http');
  }
  return response;
}

/// Runs [body], reporting what goes wrong on the network as a
/// [ToolException].
Future<T> _guard<T>(Future<T> Function(HttpClient client) body) async {
  final client = HttpClient()..connectionTimeout = _connectTimeout;
  try {
    return await body(client);
  } on ToolException {
    rethrow;
  } on TimeoutException catch (error) {
    throw ToolException(ToolFailure.network, 'Timed out: ${error.message}');
  } on HandshakeException catch (error) {
    throw ToolException(ToolFailure.network, error.message);
  } on HttpException catch (error) {
    throw ToolException(ToolFailure.network, error.message);
  } on SocketException catch (error) {
    throw ToolException(ToolFailure.network, error.message);
  } finally {
    client.close(force: true);
  }
}

/// Reads a small web page.
Future<String> fetchText(Uri url) => _guard((client) async {
  final response = await _open(client, url);
  final bytes = <int>[];
  await for (final chunk in response.timeout(_idleTimeout)) {
    bytes.addAll(chunk);
    if (bytes.length > _maxTextBytes) {
      throw const ToolException(ToolFailure.network, 'Page too large');
    }
  }
  return utf8.decode(bytes, allowMalformed: true);
});

/// Gets a tool's archive and checks it against the published checksum.
abstract interface class ToolDownloader {
  /// Returns the downloaded file, which is the caller's to delete. A file
  /// that fails the check is deleted and reported as
  /// [ToolFailure.checksumMismatch].
  Future<File> download(
    ToolRelease release, {
    required void Function(int received, int? total) onProgress,
  });
}

final class HttpToolDownloader implements ToolDownloader {
  const HttpToolDownloader(this._folder);

  /// Where partial downloads are kept.
  final Directory _folder;

  @override
  Future<File> download(
    ToolRelease release, {
    required void Function(int received, int? total) onProgress,
  }) async {
    final file = File(
      '${_folder.path}/${release.tool.name}-${release.version}.download',
    );
    try {
      await _folder.create(recursive: true);
      final actual = await _guard(
        (client) => _save(client, release, file, onProgress),
      );
      if (actual != release.checksum.hex) {
        throw ToolException(
          ToolFailure.checksumMismatch,
          'Expected ${release.checksum.hex}, got $actual',
        );
      }
      return file;
    } on FileSystemException catch (error) {
      await _discard(file);
      throw ToolException(ToolFailure.storage, error.message);
    } on ToolException {
      await _discard(file);
      rethrow;
    }
  }

  /// Writes the download to [file] and returns its checksum.
  Future<String> _save(
    HttpClient client,
    ToolRelease release,
    File file,
    void Function(int received, int? total) onProgress,
  ) async {
    final response = await _open(client, release.url);
    final total = response.contentLength >= 0
        ? response.contentLength
        : release.sizeBytes;
    final output = file.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.timeout(_idleTimeout)) {
        output.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
    } finally {
      await output.close();
    }
    // Reading it back checks what was really saved.
    final algorithm = switch (release.checksum.algorithm) {
      ChecksumAlgorithm.sha1 => sha1,
      ChecksumAlgorithm.sha256 => sha256,
    };
    return (await algorithm.bind(file.openRead()).single).toString();
  }

  Future<void> _discard(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Nothing was saved, or it is already gone.
    }
  }
}
