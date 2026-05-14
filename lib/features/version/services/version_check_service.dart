import 'dart:io';

import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/features/version/data/models/version_info.dart';
import 'package:coinalarm/features/version/data/repositories/version_repository.dart';
import 'package:coinalarm/features/version/presentation/widgets/version_update_bottomsheet.dart';
import 'package:coinalarm/features/version/presentation/widgets/version_update_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class VersionCheckService {
  final VersionRepository versionRepository;
  final SharedPreferences prefs;

  static const String _lastCheckKey = 'version_check_last_check';
  static const String _lastVersionKey = 'version_check_last_version';
  static const Duration _checkInterval = Duration(seconds: 1);

  VersionCheckService({
    required this.versionRepository,
    required this.prefs,
  });

  Future<void> checkVersion(BuildContext context) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final lastCheckTimestamp = prefs.getInt(_lastCheckKey);
      final lastCheckedVersion = prefs.getString(_lastVersionKey);

      if (lastCheckTimestamp != null && lastCheckedVersion == currentVersion) {
        final lastCheck =
            DateTime.fromMillisecondsSinceEpoch(lastCheckTimestamp);
        final now = DateTime.now();
        if (now.difference(lastCheck) < _checkInterval) {
          return;
        }
      }

      final response = await versionRepository.checkVersion(currentVersion);

      if (!response.success || response.data == null) {
        return;
      }

      final versionInfo = response.data!;

      if (versionInfo.latestRelease == null) {
        return;
      }

      final latestVersion = versionInfo.latestRelease!.version;
      if (_shouldShowUpdate(
          currentVersion, latestVersion, versionInfo.forceUpdate)) {
        await _showUpdatePrompt(context, versionInfo);
        await prefs.setInt(
            _lastCheckKey, DateTime.now().millisecondsSinceEpoch);
        await prefs.setString(_lastVersionKey, currentVersion);
      }
    } catch (e) {
      debugPrint('Version check error: $e');
    }
  }

  bool _shouldShowUpdate(
      String currentVersion, String latestVersion, bool forceUpdate) {
    if (forceUpdate) {
      return true;
    }

    try {
      final currentParts = currentVersion.split('.').map(int.parse).toList();
      final latestParts = latestVersion.split('.').map(int.parse).toList();

      for (int i = 0; i < latestParts.length; i++) {
        if (i >= currentParts.length) {
          return true;
        }
        if (latestParts[i] > currentParts[i]) {
          return true;
        }
        if (latestParts[i] < currentParts[i]) {
          return false;
        }
      }

      return false;
    } catch (e) {
      debugPrint('Version comparison error: $e');
      return false;
    }
  }

  Future<void> _showUpdatePrompt(
      BuildContext context, VersionInfo versionInfo) async {
    if (context.isMobile) {
      await VersionUpdateBottomSheet.show(
        context: context,
        versionInfo: versionInfo,
      );
    } else {
      await VersionUpdateDialog.show(
        context: context,
        versionInfo: versionInfo,
      );
    }
  }

  static Future<void> launchDownloadUrl(String? url) async {
    if (url == null || url.isEmpty) {
      return;
    }

    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static String? getDownloadUrlForPlatform(LatestRelease release) {
    if (kIsWeb) {
      return null;
    }

    if (Platform.isAndroid) {
      return 'https://play.google.com/store/apps/details?id=app.coinalarm';
    } else if (Platform.isWindows) {
      return release.windowsFileUrl;
    } else if (Platform.isMacOS) {
      return release.macosFileUrl;
    } else if (Platform.isIOS) {
      return '';
    }
    return null;
  }
}
