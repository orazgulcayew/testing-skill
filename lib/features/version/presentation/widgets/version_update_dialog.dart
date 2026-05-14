import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/features/version/data/models/version_info.dart';
import 'package:coinalarm/features/version/services/version_check_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:gap/gap.dart';

class VersionUpdateDialog extends StatelessWidget {
  final VersionInfo versionInfo;

  const VersionUpdateDialog({
    super.key,
    required this.versionInfo,
  });

  static Future<void> show({
    required BuildContext context,
    required VersionInfo versionInfo,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: !versionInfo.forceUpdate,
      useRootNavigator: true,
      builder: (context) => VersionUpdateDialog(versionInfo: versionInfo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isMobile = context.isMobile;
    final release = versionInfo.latestRelease!;
    final downloadUrl = VersionCheckService.getDownloadUrlForPlatform(release);

    return BackButtonListener(
      onBackButtonPressed: () async => !versionInfo.forceUpdate,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding:
            isMobile ? const EdgeInsets.symmetric(horizontal: 24) : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 500,
            minWidth: isMobile ? double.infinity : 400,
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!versionInfo.forceUpdate)
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.secondaryTextColor(brightness),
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
                            color: AppColors.primaryLabelBackgroundColor(
                                brightness),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'v${release.version}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color:
                                  AppColors.primaryLabelTextColor(brightness),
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
        ),
      ),
    );
  }
}
