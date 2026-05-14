import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/plan.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class PremiumPlanCard extends StatelessWidget {
  final Plan plan;
  final bool isMonthly;
  final bool isCurrentPlan;
  final VoidCallback? onSubscribe;
  final double? yearlySavings;

  const PremiumPlanCard({
    super.key,
    required this.plan,
    required this.isMonthly,
    this.isCurrentPlan = false,
    this.onSubscribe,
    this.yearlySavings,
  });

  bool get isPro => plan.slug.toLowerCase().contains('pro');

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final price = isMonthly ? plan.priceMonthly : plan.priceYearly;
    final monthlyPrice = isMonthly ? price : (plan.priceYearly / 12);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isPro && !isCurrentPlan
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.neutralColor200(brightness).withOpacity(0.3),
                  AppColors.neutralColor200(brightness).withOpacity(0.1),
                ],
              )
            : null,
        color: isPro && !isCurrentPlan ? null : AppColors.cardColor(brightness),
        border: Border.all(
          color: isCurrentPlan
              ? AppColors.primaryColor(brightness)
              : AppColors.dividerColor(brightness),
          width: isCurrentPlan ? 2 : 1,
        ),
        boxShadow: [
          if (isCurrentPlan || isPro)
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (isPro)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.blue400,
                                        AppColors.blue500,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.blue400.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'subscription.premiumPlanCard.proBadge'.tr(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              if (isPro) const Gap(6),
                              Flexible(
                                child: Text(
                                  plan.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: AppColors.primaryTextColor(
                                            brightness),
                                      ),
                                ),
                              ),
                            ],
                          ),
                          if (plan.description != null) ...[
                            const Gap(6),
                            Text(
                              plan.description!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 13,
                                    color: AppColors.secondaryTextColor(
                                        brightness),
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isCurrentPlan)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor(brightness),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor(brightness)
                                  .withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SvgIconWidget(
                              svgPath: CoinAlarmIcons.checkCircle,
                              color: Colors.white,
                              size: 14,
                            ),
                            const Gap(4),
                            Text(
                              'subscription.premiumPlanCard.currentBadge'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const Gap(16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${price.toStringAsFixed(2)}',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                                height: 1,
                                color: AppColors.primaryTextColor(brightness),
                              ),
                    ),
                    const Gap(4),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        isMonthly ? 'subscription.premiumPlanCard.priceSuffixMonthly'.tr() : 'subscription.premiumPlanCard.priceSuffixYearly'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              color: AppColors.secondaryTextColor(brightness),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
                if (!isMonthly &&
                    yearlySavings != null &&
                    yearlySavings! > 0) ...[
                  const Gap(10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber100.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.amber400.withOpacity(0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgIconWidget(
                              svgPath: CoinAlarmIcons.gift,
                              color: AppColors.amber600,
                              size: 12,
                            ),
                            const Gap(4),
                            Text(
                              'subscription.premiumPlanCard.savePercent'.tr(namedArgs: {'percent': yearlySavings!.toStringAsFixed(0)}),
                              style: const TextStyle(
                                color: AppColors.amber600,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(10),
                      Text(
                        '\$${monthlyPrice.toStringAsFixed(2)}${'subscription.premiumPlanCard.billedAnnually'.tr()}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: AppColors.secondaryTextColor(brightness),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
                const Gap(16),
                ...plan.limits.map((limit) => _buildLimitItem(context, limit)),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isCurrentPlan ? null : onSubscribe,
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          isPro ? AppColors.primaryColor(brightness) : null,
                      foregroundColor: isPro ? Colors.white : null,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: isPro ? 4 : 0,
                    ),
                    child: Text(
                      isCurrentPlan
                          ? 'subscription.premiumPlanCard.currentPlan'.tr()
                          : (isPro ? 'subscription.premiumPlanCard.upgradeToPro'.tr() : 'subscription.premiumPlanCard.subscribe'.tr()),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isPro && !isCurrentPlan)
            Positioned(
              top: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.shade400,
                      Colors.orange.shade400,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgIconWidget(
                      svgPath: CoinAlarmIcons.star,
                      color: Colors.amber.shade900,
                      size: 12,
                    ),
                    const Gap(4),
                    Text(
                      'subscription.premiumPlanCard.bestValue'.tr(),
                      style: TextStyle(
                        color: Colors.amber.shade900,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLimitItem(BuildContext context, PlanLimit limit) {
    final brightness = Theme.of(context).brightness;
    final icon = _getLimitIcon(limit.limitType);
    final label = _getLimitLabel(limit.limitType);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.neutralColor200(brightness),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIconWidget(
              svgPath: icon,
              size: 16,
              color: AppColors.iconColor(brightness),
            ),
          ),
          const Gap(10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryTextColor(brightness),
                  ),
            ),
          ),
          Text(
            limit.isUnlimited ? 'subscription.premiumPlanCard.unlimited'.tr() : limit.limitValue.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryTextColor(brightness),
                ),
          ),
        ],
      ),
    );
  }

  String _getLimitIcon(LimitType type) {
    switch (type) {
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

  String _getLimitLabel(LimitType type) {
    switch (type) {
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
}
