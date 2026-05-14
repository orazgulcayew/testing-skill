import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class DaysRemainingCard extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback? onExtend;

  const DaysRemainingCard({
    super.key,
    required this.subscription,
    this.onExtend,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final endDate = subscription.endDate;
    final difference = endDate.difference(now);
    return difference.inDays.clamp(0, 365);
  }

  Color get _statusColor {
    final days = daysRemaining;
    if (days > 14) return AppColors.blue500;
    if (days > 7) return Colors.orange;
    return Colors.red;
  }

  double get _progress {
    final days = daysRemaining;
    if (subscription.billingCycle == BillingCycle.monthly) {
      return days / 30;
    } else {
      return days / 365;
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = daysRemaining;
    final isExpiringSoon = days <= 14;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SvgIconWidget(
                    svgPath: CoinAlarmIcons.clock,
                    color: _statusColor,
                    size: 20,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'subscription.daysRemaining.subscriptionStatus'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: AppColors.secondaryTextColor(
                                Theme.of(context).brightness,
                              ),
                            ),
                      ),
                      const Gap(4),
                      Text(
                        days == 1
                            ? 'subscription.daysRemaining.daysLeftSingular'
                                .tr(namedArgs: {'days': days.toString()})
                            : 'subscription.daysRemaining.daysLeftPlural'
                                .tr(namedArgs: {'days': days.toString()}),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: _statusColor,
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progress.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.neutralColor200(
                  Theme.of(context).brightness,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
              ),
            ),
            const Gap(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'subscription.daysRemaining.renewsOn'.tr(namedArgs: {
                    'date': AppDateFormatting.formatDateDayMonthYear(
                      subscription.endDate,
                      locale: context.locale.toString(),
                    )
                  }),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.secondaryTextColor(
                          Theme.of(context).brightness,
                        ),
                      ),
                ),
                if (isExpiringSoon)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Text(
                      'subscription.daysRemaining.expiringSoon'.tr(),
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if (onExtend != null) ...[
              const Gap(12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onExtend,
                  icon: SvgIconWidget(
                    svgPath: CoinAlarmIcons.plusCircle,
                    color: AppColors.primaryTextColor(
                      Theme.of(context).brightness,
                    ),
                  ),
                  label: Text(
                      'subscription.daysRemaining.extendSubscription'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryColor(
                      Theme.of(context).brightness,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
