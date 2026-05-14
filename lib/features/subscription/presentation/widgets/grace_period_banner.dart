import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class GracePeriodBanner extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback? onRenew;

  const GracePeriodBanner({
    super.key,
    required this.subscription,
    this.onRenew,
  });

  int get hoursRemaining {
    if (subscription.gracePeriodEnd == null) return 0;
    final now = DateTime.now();
    final endDate = subscription.gracePeriodEnd!;
    final difference = endDate.difference(now);
    return difference.inHours.clamp(0, 48);
  }

  @override
  Widget build(BuildContext context) {
    final hours = hoursRemaining;
    final isExpired = subscription.status == SubscriptionStatus.expired;
    final isGracePeriod = subscription.status == SubscriptionStatus.gracePeriod;

    if (!isExpired && !isGracePeriod) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        border: Border(
          top: BorderSide(color: Colors.orange.withOpacity(0.3)),
          bottom: BorderSide(color: Colors.orange.withOpacity(0.3)),
        ),
      ),
      child: Row(
        children: [
          const SvgIconWidget(
            svgPath: CoinAlarmIcons.errorCircle,
            color: Colors.orange,
            size: 24,
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGracePeriod
                      ? 'subscription.gracePeriod.featuresPaused'.tr()
                      : 'subscription.gracePeriod.subscriptionExpired'.tr(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                ),
                const Gap(4),
                Text(
                  isGracePeriod
                      ? 'subscription.gracePeriod.payWithinHours'.tr(namedArgs: {'hours': hours.toString()})
                      : 'subscription.gracePeriod.renewToRestore'.tr(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange.shade700,
                      ),
                ),
              ],
            ),
          ),
          if (onRenew != null) ...[
            const Gap(12),
            FilledButton(
              onPressed: onRenew,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: Text('subscription.gracePeriod.renewNow'.tr()),
            ),
          ],
        ],
      ),
    );
  }
}
