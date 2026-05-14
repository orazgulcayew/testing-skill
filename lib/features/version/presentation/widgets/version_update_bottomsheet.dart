import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/features/version/data/models/version_info.dart';
import 'package:coinalarm/features/version/services/version_check_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:gap/gap.dart';

class VersionUpdateBottomSheet {
  VersionUpdateBottomSheet._();

  static Future<void> show({
    required BuildContext context,
    required VersionInfo versionInfo,
  }) async {
    final theme = Theme.of(context);

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceColor(theme.brightness),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      isDismissible: !versionInfo.forceUpdate,
      enableDrag: !versionInfo.forceUpdate,
      useRootNavigator: true,
      builder: (sheetContext) {
        return BackButtonListener(
          onBackButtonPressed: () async => !versionInfo.forceUpdate,
          child: _VersionUpdateContent(versionInfo: versionInfo),
        );
      },
    );
  }
}

class _VersionUpdateContent extends StatelessWidget {
  final VersionInfo versionInfo;

  const _VersionUpdateContent({
    required this.versionInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final release = versionInfo.latestRelease!;
    final downloadUrl = VersionCheckService.getDownloadUrlForPlatform(release);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color:
                        AppColors.neutralColor600(brightness).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            const Gap(12),
            Center(
              child: Icon(
                Icons.rocket_launch_outlined,
                size: 32,
                color: AppColors.secondaryTextColor(brightness),
              ),
            ),
            const Gap(8),
            Center(
              child: Text(
                versionInfo.forceUpdate
                    ? 'version.dialog.updateRequired'.tr()
                    : 'version.dialog.updateAvailable'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTextColor(brightness),
                ),
              ),
            ),
            const Gap(24),
            if (release.notes.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'version.dialog.whatsNew'.tr(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTextColor(brightness),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            AppColors.primaryLabelBackgroundColor(brightness),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'v${release.version}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryLabelTextColor(brightness),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Html(
                  data: release.notes,
                ),
              ),
              const Gap(24),
            ] else
              const Gap(8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (!versionInfo.forceUpdate) ...[
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          minimumSize: const Size(0, 48),
                        ),
                        child: Text(
                          'version.dialog.later'.tr(),
                          style: TextStyle(
                            color: AppColors.secondaryTextColor(brightness),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: versionInfo.forceUpdate ? 1 : 1,
                    child: FilledButton(
                      onPressed: downloadUrl != null
                          ? () async {
                              await VersionCheckService.launchDownloadUrl(
                                downloadUrl,
                              );
                              if (!versionInfo.forceUpdate) {
                                Navigator.of(context).pop();
                              }
                            }
                          : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text('version.dialog.downloadUpdate'.tr(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.neutral900,
                          )),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}
