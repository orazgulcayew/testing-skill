import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/features/subscription/data/models/plan.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ModernPlanCard extends StatelessWidget {
  final Plan plan;
  final bool isMonthly;
  final bool isCurrentPlan;
  final bool isFeatured;
  final VoidCallback? onSubscribe;
  final VoidCallback onExtend;
  const ModernPlanCard({
    super.key,
    required this.plan,
    required this.isMonthly,
    this.isCurrentPlan = false,
    this.isFeatured = false,
    this.onSubscribe,
    required this.onExtend,
  });

  static const List<LimitType> _limitOrder = [
    LimitType.alarms,
    LimitType.watchlists,
    LimitType.tickersPerWatchlist,
    LimitType.indicators,
  ];

  static String _limitLabelKey(LimitType type) {
    switch (type) {
      case LimitType.alarms:
        return 'subscription.limitTypes.alarms';
      case LimitType.watchlists:
        return 'subscription.limitTypes.watchlists';
      case LimitType.tickersPerWatchlist:
        return 'subscription.limitTypes.tickersPerWatchlist';
      case LimitType.indicators:
        return 'subscription.limitTypes.indicators';
      default:
        return type.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isFree = plan.priceMonthly == 0 && plan.priceYearly == 0;
    final price =
        isMonthly ? plan.priceMonthly : (isFree ? 0.0 : plan.priceYearly / 12);
    final yearlyTotal = plan.priceYearly;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.cardColor(brightness),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTextColor(brightness),
                  ),
                ),
              ),
              if (isCurrentPlan)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.selectedItemColor(brightness),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'subscription.planCard.activePlan'.tr(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.neutralColor100(brightness),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            plan.description ?? '',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.secondaryTextColor(brightness),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (!isFree)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '\$',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iconColor(brightness),
                    ),
                  ),
                ),
              Text(
                isFree ? '\$0' : price.toStringAsFixed(2),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.02,
                  color: AppColors.primaryTextColor(brightness),
                ),
              ),
              const SizedBox(width: 2),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'subscription.planCard.priceSuffixMonthly'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryTextColor(brightness),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 18,
            child: _BillingNote(
              isFree: isFree,
              isMonthly: isMonthly,
              plan: plan,
              yearlyTotal: yearlyTotal,
            ),
          ),
          const Gap(20),
          Divider(height: 1, color: AppColors.dividerColor(brightness)),
          const Gap(20),
          _FeaturesList(plan: plan, isFeatured: isFeatured),
          const Gap(24),
          const Spacer(),
          _PlanButton(
            plan: plan,
            isCurrentPlan: isCurrentPlan,
            isFeatured: isFeatured,
            onSubscribe: onSubscribe,
            onExtend: onExtend,
          ),
        ],
      ),
    );
  }
}

class _BillingNote extends StatelessWidget {
  final bool isFree;
  final bool isMonthly;
  final Plan plan;
  final double yearlyTotal;

  const _BillingNote({
    required this.isFree,
    required this.isMonthly,
    required this.plan,
    required this.yearlyTotal,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = AppColors.secondaryTextColor(brightness);
    if (isFree) {
      return Text(
        'subscription.planCard.alwaysFree'.tr(),
        style: TextStyle(fontSize: 12, color: color),
      );
    }
    final amountStr = '\$${yearlyTotal.toStringAsFixed(2)}';
    final savings = (plan.priceMonthly * 12) - yearlyTotal;
    final savingsStr = '\$${savings.toStringAsFixed(2)}';

    if (isMonthly) {
      return Row(
        children: [
          Text(
            'subscription.planCard.goYearly'.tr(),
            style: TextStyle(fontSize: 12, color: color),
          ),
          if (savings > 0) ...[
            const Gap(4),
            Text(
              'subscription.planCard.savePerYear'.tr(namedArgs: {'amount': savingsStr}),
              style: TextStyle(
                fontSize: 12,
                color: AppColors.successTextColor(brightness),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      );
    }

    return Row(
      children: [
        Text(
          'subscription.planCard.yearlyTotal'.tr(namedArgs: {'amount': amountStr}),
          style: TextStyle(fontSize: 12, color: color),
        ),
        if (savings > 0) ...[
          const Gap(4),
          Text(
            'subscription.planCard.savePerYearBullet'.tr(namedArgs: {'amount': savingsStr}),
            style: TextStyle(
              fontSize: 12,
              color: AppColors.successTextColor(brightness),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _FeaturesList extends StatelessWidget {
  final Plan plan;
  final bool isFeatured;

  const _FeaturesList({required this.plan, this.isFeatured = false});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final features = ModernPlanCard._limitOrder.map((type) {
      final limit = plan.getLimitByType(type);
      final value = limit == null
          ? '—'
          : (limit.isUnlimited ? '∞' : limit.limitValue.toString());
      return _FeatureRow(
        label: ModernPlanCard._limitLabelKey(type).tr(),
        value: value,
        brightness: brightness,
      );
    }).toList();

    return Column(
      children: features
          .expand((feature) => [
                feature,
                if (feature != features.last) const SizedBox(height: 10),
              ])
          .toList(),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String label;
  final String value;
  final Brightness brightness;

  const _FeatureRow({
    required this.label,
    required this.value,
    required this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Checkmark icon
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.inputFillColor(brightness),
            border: Border.all(
              color: AppColors.dividerColor(brightness),
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              '✓',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.successTextColor(brightness),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Label
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.primaryTextColor(brightness),
            ),
          ),
        ),
        // Value
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.iconColor(brightness),
          ),
        ),
      ],
    );
  }
}

class _PlanButton extends StatelessWidget {
  final Plan plan;
  final bool isCurrentPlan;
  final bool isFeatured;
  final VoidCallback? onSubscribe;
  final VoidCallback onExtend;

  const _PlanButton({
    required this.plan,
    required this.isCurrentPlan,
    required this.isFeatured,
    this.onSubscribe,
    required this.onExtend,
  });

  @override
  Widget build(BuildContext context) {
    final isFree = plan.priceMonthly == 0 && plan.priceYearly == 0;

    if (isFree) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () {
            context.showSnackBar(
              message: 'subscription.planCard.freePlanForeverMessage'.tr(),
              type: SnackBarType.default_,
            );
          },
          child: Text(
            'subscription.planCard.foreverFree'.tr(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
    if (isCurrentPlan) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onExtend,
          child: Text(
            'subscription.planCard.extendCurrent'.tr(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onSubscribe,
        child: Text(
          isFree ? 'subscription.planCard.foreverFree'.tr() : 'subscription.planCard.subscribe'.tr(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
