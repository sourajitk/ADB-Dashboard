import 'package:adb_dashboard/features/tools/data/host_system.dart';
import 'package:adb_dashboard/features/tools/data/release_parsers.dart';
import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:flutter_test/flutter_test.dart';

final _base = Uri.parse('https://dl.example.test/android/repository/');
final _sha1 = 'a' * 40;
final _sha256 = 'b' * 64;

String _manifest({String checksum = '', String micro = '<micro>4</micro>'}) =>
    '''
<sdk:sdk-repository>
<remotePackage path="build-tools;1.0">
 <revision><major>1</major><minor>0</minor></revision>
</remotePackage>
<remotePackage path="platform-tools">
 <revision><major>37</major><minor>0</minor>$micro</revision>
 <archives>
  <archive><complete><size>100</size>
   <checksum type="sha1">$checksum</checksum>
   <url>platform-tools_r37.0.4-darwin.zip</url></complete>
   <host-os>macosx</host-os></archive>
  <archive><complete><size>200</size>
   <checksum type="sha1">${'c' * 40}</checksum>
   <url>platform-tools_r37.0.4-win.zip</url></complete>
   <host-os>windows</host-os></archive>
  <archive><complete><size>300</size>
   <checksum type="sha1">${'d' * 40}</checksum>
   <url>platform-tools_r37.0.4-linux.zip</url></complete>
   <host-os>linux</host-os></archive>
 </archives>
</remotePackage>
</sdk:sdk-repository>
''';

String _release({String? digest}) {
  final digestField = digest == null ? '' : '"digest": "$digest",';
  String asset(String name) =>
      '{"name": "$name", "size": 9, $digestField '
      '"browser_download_url": "https://github.test/$name"}';
  return '''
{"tag_name": "v5.1", "assets": [
  ${asset('scrcpy-macos-aarch64-v5.1.tar.gz')},
  ${asset('scrcpy-macos-x86_64-v5.1.tar.gz')},
  ${asset('scrcpy-win64-v5.1.zip')},
  ${asset('scrcpy-winarm64-v5.1.zip')},
  ${asset('scrcpy-linux-x86_64-v5.1.tar.gz')},
  ${asset('scrcpy-server-v5.1')}
]}''';
}

void main() {
  group('platform-tools', () {
    test('picks the build for each computer', () {
      final manifest = _manifest(checksum: _sha1);
      final mac = parsePlatformTools(
        manifest,
        const HostSystem(HostOs.macos, HostCpu.arm64),
        _base,
      )!;
      expect(mac.version, '37.0.4');
      expect(mac.url.toString(), '${_base}platform-tools_r37.0.4-darwin.zip');
      expect(mac.checksum.algorithm, ChecksumAlgorithm.sha1);
      expect(mac.checksum.hex, _sha1);
      expect(mac.sizeBytes, 100);

      final windowsArm = parsePlatformTools(
        manifest,
        const HostSystem(HostOs.windows, HostCpu.arm64),
        _base,
      )!;
      expect(windowsArm.url.path, endsWith('-win.zip'));
    });

    test('has no build for Linux on arm64 or an unknown computer', () {
      final manifest = _manifest(checksum: _sha1);
      const arm = HostSystem(HostOs.linux, HostCpu.arm64);
      expect(parsePlatformTools(manifest, arm, _base), isNull);
      expect(parsePlatformTools(manifest, null, _base), isNull);
    });

    test('accepts a version without a micro part', () {
      final release = parsePlatformTools(
        _manifest(checksum: _sha1, micro: ''),
        const HostSystem(HostOs.linux, HostCpu.x64),
        _base,
      )!;
      expect(release.version, '37.0');
    });

    test('refuses a download that has no usable checksum', () {
      expect(
        () => parsePlatformTools(
          _manifest(checksum: 'not-a-checksum'),
          const HostSystem(HostOs.macos, HostCpu.x64),
          _base,
        ),
        throwsA(
          isA<ToolException>().having(
            (e) => e.failure,
            'failure',
            ToolFailure.noChecksum,
          ),
        ),
      );
    });
  });

  group('scrcpy', () {
    test('picks the build for each computer and drops the v', () {
      const hosts = {
        HostSystem(HostOs.macos, HostCpu.arm64): 'scrcpy-macos-aarch64-v5.1',
        HostSystem(HostOs.macos, HostCpu.x64): 'scrcpy-macos-x86_64-v5.1',
        HostSystem(HostOs.windows, HostCpu.x64): 'scrcpy-win64-v5.1',
        HostSystem(HostOs.windows, HostCpu.arm64): 'scrcpy-winarm64-v5.1',
        HostSystem(HostOs.linux, HostCpu.x64): 'scrcpy-linux-x86_64-v5.1',
      };
      final json = _release(digest: 'sha256:${_sha256.toUpperCase()}');
      hosts.forEach((host, file) {
        final release = parseScrcpy(json, host)!;
        expect(release.version, '5.1');
        expect(release.url.path, contains(file));
        expect(release.checksum.hex, _sha256);
        expect(release.checksum.algorithm, ChecksumAlgorithm.sha256);
      });
    });

    test('has no build for Linux on arm64', () {
      expect(
        parseScrcpy(
          _release(digest: 'sha256:$_sha256'),
          const HostSystem(HostOs.linux, HostCpu.arm64),
        ),
        isNull,
      );
    });

    test('refuses a build with no checksum', () {
      for (final digest in [null, 'sha256:short', 'md5:${'e' * 32}']) {
        expect(
          () => parseScrcpy(
            _release(digest: digest),
            const HostSystem(HostOs.macos, HostCpu.arm64),
          ),
          throwsA(isA<ToolException>()),
          reason: '$digest',
        );
      }
    });

    test('reports a page that is not a release as a network failure', () {
      for (final body in ['<html>', '[]', '{"tag_name": 1}']) {
        expect(
          () => parseScrcpy(body, const HostSystem(HostOs.macos, HostCpu.x64)),
          throwsA(
            isA<ToolException>().having(
              (e) => e.failure,
              'failure',
              ToolFailure.network,
            ),
          ),
          reason: body,
        );
      }
    });
  });

  test('compares versions by number, not by text', () {
    expect(compareVersions('37.0.4', '37.0.4'), 0);
    expect(compareVersions('37.0.10', '37.0.9'), greaterThan(0));
    expect(compareVersions('5.1', '5.1.0'), 0);
    expect(compareVersions('5.1', '5.2'), lessThan(0));
    expect(compareVersions('36.9', '37.0'), lessThan(0));
  });
}
