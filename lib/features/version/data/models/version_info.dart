class VersionInfo {
  final bool forceUpdate;
  final LatestRelease? latestRelease;

  const VersionInfo({
    required this.forceUpdate,
    this.latestRelease,
  });

  factory VersionInfo.fromJson(Map<String, dynamic> json) {
    return VersionInfo(
      forceUpdate: json['force_update'] as bool? ?? false,
      latestRelease: json['latest_release'] != null
          ? LatestRelease.fromJson(json['latest_release'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'force_update': forceUpdate,
      'latest_release': latestRelease?.toJson(),
    };
  }
}

class LatestRelease {
  final String version;
  final String minVersion;
  final String notes;
  final String? apkFileUrl;
  final String? windowsFileUrl;
  final String? macosFileUrl;
  final DateTime? created;

  const LatestRelease({
    required this.version,
    required this.minVersion,
    required this.notes,
    this.apkFileUrl,
    this.windowsFileUrl,
    this.macosFileUrl,
    this.created,
  });

  factory LatestRelease.fromJson(Map<String, dynamic> json) {
    return LatestRelease(
      version: json['version'] as String,
      minVersion: json['min_version'] as String,
      notes: json['notes'] as String? ?? '',
      apkFileUrl: json['apk_file_url'] as String?,
      windowsFileUrl: json['windows_file_url'] as String?,
      macosFileUrl: json['macos_file_url'] as String?,
      created: json['created'] != null
          ? DateTime.parse(json['created'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'min_version': minVersion,
      'notes': notes,
      'apk_file_url': apkFileUrl,
      'windows_file_url': windowsFileUrl,
      'macos_file_url': macosFileUrl,
      'created': created?.toIso8601String(),
    };
  }
}
