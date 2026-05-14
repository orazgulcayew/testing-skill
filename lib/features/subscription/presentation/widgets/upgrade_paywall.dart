import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class UpgradePaywall extends StatelessWidget {
  final LimitType limitType;
  final int currentUsage;
  final int limit;
  final String? featureName;

  const UpgradePaywall({
    super.key,
    required this.limitType,
    required this.currentUsage,
    required this.limit,
    this.featureName,
  });

  String get _featureLabel {
    if (featureName != null) return featureName!;
    switch (limitType) {
      case LimitType.alarms:
        return 'subscription.limitTypes.alarms'.tr();
      case LimitType.watchlists:
        return 'subscription.limitTypes.watchlists'.tr();
      case LimitType.tickersPerWatchlist:
        return 'subscription.limitTypes.tickersPerWatchlist'.tr();
      case LimitType.drawings:
        return 'subscription.limitTypes.drawings'.tr();
      case LimitType.indicators:
        return 'subscription.limitTypes.indicators'.tr();
    }
  }

  String get _featureIcon {
    switch (limitType) {
      case LimitType.alarms:
        return CoinAlarmIcons.bell;
      case LimitType.watchlists:
        return CoinAlarmIcons.watchlistsFeature;
      case LimitType.tickersPerWatchlist:
        return CoinAlarmIcons.chartRealtime;
      case LimitType.drawings:
        return CoinAlarmIcons.chartDrawings;
      case LimitType.indicators:
        return DrawingIcons.indicators;
    }
  }

  String get _benefitDescription {
    switch (limitType) {
      case LimitType.alarms:
        return 'subscription.upgradePaywall.benefitAlarms'.tr();
      case LimitType.watchlists:
        return 'subscription.upgradePaywall.benefitWatchlists'.tr();
      case LimitType.tickersPerWatchlist:
        return 'subscription.upgradePaywall.benefitTickersPerWatchlist'.tr();
      case LimitType.drawings:
        return 'subscription.upgradePaywall.benefitDrawings'.tr();
      case LimitType.indicators:
        return 'subscription.upgradePaywall.benefitIndicators'.tr();
    }
  }

  static void show(
    BuildContext context, {
    required LimitType limitType,
    required int currentUsage,
    required int limit,
    String? featureName,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UpgradePaywall(
        limitType: limitType,
        currentUsage: currentUsage,
        limit: limit,
        featureName: featureName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.neutralColor300(
                      Theme.of(context).brightness,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Gap(24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          AppColors.primaryColor(Theme.of(context).brightness)
                              .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SvgIconWidget(
                      svgPath: _featureIcon,
                      color:
                          AppColors.primaryColor(Theme.of(context).brightness),
                      size: 24,
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'subscription.upgradePaywall.title'.tr(),
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const Gap(4),
                        Text(
                          'subscription.upgradePaywall.description'.tr(namedArgs: {'limit': limit.toString(), 'feature': _featureLabel.toLowerCase()}),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.secondaryTextColor(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor(Theme.of(context).brightness)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryColor(Theme.of(context).brightness)
                        .withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    SvgIconWidget(
                      svgPath: CoinAlarmIcons.checkCircle,
                      color:
                          AppColors.primaryColor(Theme.of(context).brightness),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Text(
                        _benefitDescription,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.primaryColor(
                                Theme.of(context).brightness,
                              ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(24),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: currentUsage / limit,
                  minHeight: 8,
                  backgroundColor: AppColors.neutralColor200(
                    Theme.of(context).brightness,
                  ),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Colors.red,
                  ),
                ),
              ),
              const Gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'subscription.upgradePaywall.usage'.tr(namedArgs: {'current': currentUsage.toString(), 'limit': limit.toString()}),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryTextColor(
                            Theme.of(context).brightness,
                          ),
                        ),
                  ),
                  Text(
                    'subscription.upgradePaywall.upgradeForUnlimited'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryColor(
                            Theme.of(context).brightness,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const Gap(32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/subscription');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryColor(
                      Theme.of(context).brightness,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    'subscription.upgradePaywall.upgradeToPro'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const Gap(12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('subscription.upgradePaywall.maybeLater'.tr()),
                ),
              ),
              const Gap(8),
            ],
          ),
        ),
      ),
    );
  }
}
