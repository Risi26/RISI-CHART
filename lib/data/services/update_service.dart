import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata for a release discovered on public GitHub Releases.
@immutable
class ReleaseInfo {
  const ReleaseInfo({
    required this.tagName,
    required this.version,
    required this.releaseNotes,
    required this.assetName,
    required this.downloadUrl,
    required this.assetSizeBytes,
    required this.htmlUrl,
  });

  final String tagName;
  final String version;
  final String releaseNotes;
  final String assetName;
  final String downloadUrl;
  final int assetSizeBytes;
  final String htmlUrl;
}

/// Checks public GitHub Releases, downloads APK assets with live progress,
/// and launches Android's native package installer.
class UpdateService {
  UpdateService({
    this.owner = 'Risi26',
    this.repo = 'RISI-CHART',
  });

  static const MethodChannel _channel = MethodChannel(
    'com.risichart.risi_chart/updater',
  );

  final String owner;
  final String repo;

  Future<String> getInstalledVersion() async {
    try {
      final version = await _channel.invokeMethod<String>('getAppVersion');
      if (version != null && version.trim().isNotEmpty) {
        return version.trim();
      }
    } catch (_) {
      // Fallback for non-Android platforms or unit tests.
    }
    return '1.4.0';
  }

  /// Strips leading 'v'/'V' and optional '+build' suffix for clean comparison.
  static String normalizeVersion(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    final plusIndex = cleaned.indexOf('+');
    if (plusIndex != -1) {
      cleaned = cleaned.substring(0, plusIndex);
    }
    return cleaned.trim();
  }

  /// Returns > 0 if [latest] is newer than [current], 0 if equal, < 0 if older.
  static int compareVersions(String current, String latest) {
    List<int> parseParts(String version) {
      final clean = normalizeVersion(version).split('-').first;
      return clean
          .split('.')
          .map((part) => int.tryParse(part) ?? 0)
          .toList();
    }

    final a = parseParts(current);
    final b = parseParts(latest);
    final maxLen = a.length > b.length ? a.length : b.length;

    for (var i = 0; i < maxLen; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (bv != av) return bv.compareTo(av);
    }
    return 0;
  }

  Future<ReleaseInfo> fetchLatestRelease() async {
    final uri = Uri.https('api.github.com', '/repos/$owner/$repo/releases/latest');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 15);

    try {
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, 'RISI-CHART-Updater');
      req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');

      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode == 404) {
        throw HttpException(
          'No published release found yet for $owner/$repo.',
        );
      }
      if (res.statusCode != 200) {
        throw HttpException('GitHub returned status ${res.statusCode}.');
      }

      final data = jsonDecode(body);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Unexpected GitHub release response.');
      }

      final tagName = (data['tag_name'] as String?) ?? '';
      final releaseNotes = (data['body'] as String?) ?? '';
      final htmlUrl = (data['html_url'] as String?) ?? '';
      final rawAssets = (data['assets'] as List<dynamic>?) ?? const [];

      Map<String, dynamic>? apkAsset;
      for (final item in rawAssets) {
        if (item is Map<String, dynamic>) {
          final name = ((item['name'] as String?) ?? '').toLowerCase();
          if (name.endsWith('.apk')) {
            apkAsset = item;
            break;
          }
        }
      }

      if (apkAsset == null) {
        throw HttpException(
          'Release $tagName does not contain an APK file yet.',
        );
      }

      return ReleaseInfo(
        tagName: tagName,
        version: normalizeVersion(tagName),
        releaseNotes: releaseNotes.trim(),
        assetName: (apkAsset['name'] as String?) ?? 'risi_chart_update.apk',
        downloadUrl: (apkAsset['browser_download_url'] as String?) ?? '',
        assetSizeBytes: (apkAsset['size'] as int?) ?? 0,
        htmlUrl: htmlUrl,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads the public APK asset to cache/updates while reporting progress.
  Future<String> downloadApk({
    required ReleaseInfo release,
    required void Function(double progress) onProgress,
  }) async {
    if (release.downloadUrl.isEmpty) {
      throw const HttpException('Missing release APK download URL.');
    }

    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 20);

    try {
      final req = await client.getUrl(Uri.parse(release.downloadUrl));
      req.headers.set(HttpHeaders.userAgentHeader, 'RISI-CHART-Updater');
      final response = await req.close();

      if (response.statusCode != 200) {
        throw HttpException(
          'APK download failed (HTTP ${response.statusCode}).',
        );
      }

      final tempDir = await getTemporaryDirectory();
      final updatesDir = Directory(p.join(tempDir.path, 'updates'));
      if (!await updatesDir.exists()) {
        await updatesDir.create(recursive: true);
      }

      final safeName = release.assetName.replaceAll(
        RegExp(r'[^a-zA-Z0-9._-]+'),
        '_',
      );
      final targetFile = File(p.join(updatesDir.path, safeName));
      final sink = targetFile.openWrite();

      final totalBytes = response.contentLength > 0
          ? response.contentLength
          : release.assetSizeBytes;
      var receivedBytes = 0;

      try {
        await for (final chunk in response) {
          sink.add(chunk);
          receivedBytes += chunk.length;
          if (totalBytes > 0) {
            onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
          }
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      onProgress(1.0);
      return targetFile.path;
    } finally {
      client.close(force: true);
    }
  }

  Future<bool> canInstallPackages() async {
    try {
      return (await _channel.invokeMethod<bool>('canInstallPackages')) ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> openInstallPermissionSettings() async {
    await _channel.invokeMethod<void>('openInstallPermissionSettings');
  }

  /// Opens Android's native installer for [apkPath]. Returns false if the user
  /// needs to grant "Install unknown apps" permission first.
  Future<bool> installApk(String apkPath) async {
    final allowed = await canInstallPackages();
    if (!allowed) {
      await openInstallPermissionSettings();
      return false;
    }
    final launched = await _channel.invokeMethod<bool>('installApk', {
      'path': apkPath,
    });
    return launched ?? false;
  }
}
