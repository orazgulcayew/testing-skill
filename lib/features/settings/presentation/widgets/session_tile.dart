import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/auth/data/models/user_session.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SessionTile extends StatelessWidget {
  final UserSession session;
  final bool isCurrentSession;
  final VoidCallback onRevoke;

  const SessionTile({
    super.key,
    required this.session,
    required this.isCurrentSession,
    required this.onRevoke,
  });

  String _getDeviceLabel() {
    if (session.deviceName != null && session.deviceName!.isNotEmpty) {
      return session.deviceName!;
    }
    if (session.deviceType != null && session.deviceType!.isNotEmpty) {
      return session.deviceType!;
    }
    return '${session.platform} ${session.browser ?? session.os ?? ''}'.trim();
  }

  String _getLocation() {
    final parts = <String>[];
    if (session.city != null && session.city!.isNotEmpty) {
      parts.add(session.city!);
    }
    if (session.country != null && session.country!.isNotEmpty) {
      parts.add(session.country!);
    }
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final deviceLabel = _getDeviceLabel();
    final location = _getLocation();
    final lastActive = AppDateFormatting.formatDateMonthHourMinuteYear(
      session.lastActiveAt,
      locale: context.locale.toString(),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardColor(brightness),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgIconWidget(
                svgPath: CoinAlarmIcons.devices,
                size: 24,
                color: AppColors.primaryTextColor(brightness),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deviceLabel.isEmpty
                                ? 'Unknown device'
                                : deviceLabel,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryTextColor(brightness),
                                ),
                          ),
                        ),
                        if (isCurrentSession)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successTextColor(brightness)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.successTextColor(brightness)
                                    .withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              'settings.sessions.currentSession'.tr(),
                              style: TextStyle(
                                color: AppColors.successTextColor(brightness),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Gap(4),
                    Text(
                      '${session.platform}${session.browser != null ? ' • ${session.browser}' : ''}${session.os != null ? ' • ${session.os}' : ''}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (location.isNotEmpty) ...[
                      const Gap(4),
                      Text(
                        location,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryTextColor(brightness),
                            ),
                      ),
                    ],
                    const Gap(4),
                    Text(
                      '${'settings.sessions.lastActive'.tr()}: $lastActive',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                          ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onRevoke,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
                child: Text('settings.sessions.revoke'.tr()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
