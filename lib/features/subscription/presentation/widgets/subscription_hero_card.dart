import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:coinalarm/features/subscription/data/models/user_limits.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class SubscriptionHeroCard extends StatelessWidget {
  final Subscription? subscription;
  final UserLimits limits;
  final VoidCallback? onExtend;
  final VoidCallback? onCancel;

  const SubscriptionHeroCard({
    super.key,
    this.subscription,
    required this.limits,
    this.onExtend,
    this.onCancel,
  });

  int get _daysRemaining {
    if (subscription == null) return 0;
    final now = DateTime.now();
    final endDate = subscription!.endDate;
    final difference = endDate.difference(now);
    return difference.inDays.clamp(0, 365);
  }

  double get _subscriptionProgress {
    if (subscription == null) return 0;
    final days = _daysRemaining;
    if (subscription!.billingCycle == BillingCycle.monthly) {
      return (days / 30).clamp(0.0, 1.0);
    } else {
      return (days / 365).clamp(0.0, 1.0);
    }
  }

  Color _getStatusColor(Brightness brightness) {
    if (subscription == null) return AppColors.neutral400;

    final days = _daysRemaining;
    if (!subscription!.isActive && !subscription!.isInGracePeriod) {
      return AppColors.neutral400;
    }

    if (days <= 7) return AppColors.red300;
    if (days <= 14) return AppColors.amber500;
    return AppColors.primaryColorInverse(brightness);
  }

  static const double _bentoCardHeight = 140;
  static const double _bentoGap = 16;
  static const double _bentoRadius = 16;
  static const double _progressBarHeight = 4;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final hasActiveSubscription = subscription != null &&
        (subscription!.isActive || subscription!.isInGracePeriod);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const minCellWidth = 200.0;
            final crossAxisCount =
                (constraints.maxWidth / (minCellWidth + _bentoGap))
                    .floor()
                    .clamp(1, 5);
            final cellWidth =
                (constraints.maxWidth - (crossAxisCount - 1) * _bentoGap) /
                    crossAxisCount;

            return Wrap(
              spacing: _bentoGap,
              runSpacing: _bentoGap,
              children: [
                _BentoSubscriptionCard(
                  subscription: subscription,
                  daysRemaining: _daysRemaining,
                  progress: _subscriptionProgress,
                  statusColor: _getStatusColor(brightness),
                  width: cellWidth,
                  height: _bentoCardHeight,
                ),
                _BentoLimitCard(
                  iconPath: CoinAlarmIcons.bell,
                  label: 'home.stats.activeAlarms'.tr(),
                  limitType: LimitType.alarms,
                  limits: limits,
                  width: cellWidth,
                  height: _bentoCardHeight,
                ),
                _BentoLimitCard(
                  iconPath: CoinAlarmIcons.watchlistsFeature,
                  label: 'home.stats.watchlists'.tr(),
                  limitType: LimitType.watchlists,
                  limits: limits,
                  width: cellWidth,
                  height: _bentoCardHeight,
                ),
                _BentoLimitCard(
                  iconPath: DrawingIcons.indicators,
                  label: 'home.subscription.indicators'.tr(),
                  limitType: LimitType.indicators,
                  limits: limits,
                  width: cellWidth,
                  height: _bentoCardHeight,
                ),
                _BentoLimitCard(
                  iconPath: CoinAlarmIcons.chartRealtime,
                  label: 'subscription.heroCard.tickersPerList'.tr(),
                  limitType: LimitType.tickersPerWatchlist,
                  limits: limits,
                  width: cellWidth,
                  height: _bentoCardHeight,
                ),
              ],
            );
          },
        ),
        if (hasActiveSubscription &&
            (onExtend != null || onCancel != null)) ...[
          const Gap(16),
          Row(
            children: [
              if (onExtend != null)
                Expanded(
                  child: FilledButton(
                    onPressed: onExtend,
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          AppColors.primaryColorInverse(brightness),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Extend',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              if (onExtend != null && onCancel != null) const Gap(12),
              if (onCancel != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      minimumSize: const Size(double.infinity, 48),
                      side: BorderSide(
                        color: AppColors.dividerColor(brightness),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.primaryTextColor(brightness),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BentoSubscriptionCard extends StatelessWidget {
  final Subscription? subscription;
  final int daysRemaining;
  final double progress;
  final Color statusColor;
  final double width;
  final double height;

  const _BentoSubscriptionCard({
    this.subscription,
    required this.daysRemaining,
    required this.progress,
    required this.statusColor,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final hasActive = subscription != null &&
        (subscription!.isActive || subscription!.isInGracePeriod);

    return SizedBox(
      width: width,
      height: height,
      child: _BentoCard(
        width: width,
        height: height,
        progress: progress,
        progressColor: statusColor,
        isWarning: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.neutral700,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: SvgIconWidget(
                    svgPath: hasActive
                        ? CoinAlarmIcons.crown
                        : CoinAlarmIcons.infoCircle,
                    color: AppColors.iconColor(brightness),
                    size: 18,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasActive
                      ? (subscription!.plan?.name ?? 'Premium Plan')
                      : 'No Active Subscription',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.secondaryTextColor(brightness),
                        fontWeight: FontWeight.w500,
                        fontSize: 0.85 * 14,
                      ),
                ),
                const Gap(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      hasActive ? '$daysRemaining' : '—',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: hasActive
                                    ? statusColor
                                    : AppColors.primaryTextColor(brightness),
                              ),
                    ),
                    if (hasActive) ...[
                      Text(
                        'subscription.heroCard.daysLeft'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.neutral600,
                              fontSize: 14,
                            ),
                      ),
                    ] else
                      Text(
                        'subscription.heroCard.unlockPremiumFeatures'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryTextColor(brightness),
                            ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BentoLimitCard extends StatelessWidget {
  final String iconPath;
  final String label;
  final LimitType limitType;
  final UserLimits limits;
  final double width;
  final double height;

  const _BentoLimitCard({
    required this.iconPath,
    required this.label,
    required this.limitType,
    required this.limits,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final limitInfo = limits.getLimit(limitType);
    final current = limitInfo?.current ?? 0;
    final limit = limitInfo?.limit ?? 0;
    final isUnlimited = limitInfo?.isUnlimited ?? false;
    final atLimit = !isUnlimited && limit > 0 && current >= limit;
    final progress = (limit > 0 && !isUnlimited)
        ? (current / limit).clamp(0.0, 1.0)
        : (isUnlimited ? 1.0 : 0.0);
    final progressColor = atLimit
        ? AppColors.candleRedColor
        : AppColors.primaryColorInverse(brightness);

    return SizedBox(
      width: width,
      height: height,
      child: _BentoCard(
        width: width,
        height: height,
        progress: progress,
        progressColor: progressColor,
        isWarning: atLimit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.neutral700,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: SvgIconWidget(
                svgPath: iconPath,
                color: atLimit
                    ? AppColors.candleRedColor
                    : AppColors.iconColor(brightness),
                size: 18,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryTextColor(brightness),
                        fontWeight: FontWeight.w500,
                        fontSize: 0.85 * 14,
                      ),
                ),
                const Gap(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$current',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: atLimit
                                    ? AppColors.candleRedColor
                                    : AppColors.primaryTextColor(brightness),
                              ),
                    ),
                    Text(
                      ' / ${isUnlimited ? "∞" : limit}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.neutral600,
                            fontSize: 14,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  final double width;
  final double height;
  final double progress;
  final Color progressColor;
  final bool isWarning;
  final Widget child;

  const _BentoCard({
    required this.width,
    required this.height,
    required this.progress,
    required this.progressColor,
    required this.isWarning,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceColor(brightness),
        border: Border.all(color: AppColors.dividerColor(brightness)),
        borderRadius: BorderRadius.circular(SubscriptionHeroCard._bentoRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth * progress.clamp(0.0, 1.0);
                return SizedBox(
                  width: w,
                  height: SubscriptionHeroCard._progressBarHeight,
                  child: ColoredBox(
                    color: progressColor.withOpacity(0.8),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
