import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:coinalarm/features/subscription/data/models/user_limits.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SubscriptionUsageCard extends StatelessWidget {
  final UserLimits limits;

  const SubscriptionUsageCard({super.key, required this.limits});

  static const List<LimitType> _displayOrder = [
    LimitType.alarms,
    LimitType.watchlists,
    LimitType.tickersPerWatchlist,
    LimitType.indicators,
  ];

  static String _label(LimitType type) {
    switch (type) {
      case LimitType.alarms:
        return 'subscription.limitTypes.alarms'.tr();
      case LimitType.watchlists:
        return 'subscription.limitTypes.watchlists'.tr();
      case LimitType.tickersPerWatchlist:
        return 'subscription.limitTypes.tickersPerWatchlist'.tr();
      case LimitType.indicators:
        return 'subscription.limitTypes.indicators'.tr();
      default:
        return type.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    const double minItemWidth = 180;
    const double spacing = 16;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'subscription.usageStats.yourUsage'.tr(),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final double availableWidth = constraints.maxWidth;

            int crossAxisCount =
                ((availableWidth + spacing) / (minItemWidth + spacing)).floor();
            crossAxisCount = crossAxisCount.clamp(1, _displayOrder.length);

            final double itemWidth =
                (availableWidth - (spacing * (crossAxisCount - 1))) /
                    crossAxisCount;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: _displayOrder.map((type) {
                return SizedBox(
                  width: itemWidth,
                  child: _UsageItem(
                    label: _label(type),
                    current: limits.getCurrentUsage(type),
                    limit: limits.getLimitValue(type),
                    isUnlimited: limits.isUnlimited(type),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _UsageItem extends StatelessWidget {
  final String label;
  final int current;
  final int limit;
  final bool isUnlimited;

  const _UsageItem({
    required this.label,
    required this.current,
    required this.limit,
    required this.isUnlimited,
  });
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final effectiveLimit = limit > 0 ? limit : 1;
    final progress =
        isUnlimited ? 1.0 : (current / effectiveLimit).clamp(0.0, 1.0);
    final valueText = isUnlimited ? '$current / ∞' : '$current / $limit';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.secondaryTextColor(brightness),
              ),
            ),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primaryTextColor(brightness),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Gap(6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.dividerColor(brightness),
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.selectedItemColor(brightness),
            ),
          ),
        ),
      ],
    );
  }
}
