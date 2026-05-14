import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/payment.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class PaymentHistoryTile extends StatelessWidget {
  final Payment payment;

  const PaymentHistoryTile({
    super.key,
    required this.payment,
  });

  Color _getStatusColor(PaymentStatus status, Brightness brightness) {
    switch (status) {
      case PaymentStatus.confirmed:
        return AppColors.successTextColor(brightness);
      case PaymentStatus.pending:
      case PaymentStatus.confirming:
        return AppColors.warning;
      case PaymentStatus.failed:
      case PaymentStatus.expired:
        return AppColors.error;
    }
  }

  String _getStatusIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.confirmed:
        return CoinAlarmIcons.checkCircle;
      case PaymentStatus.pending:
      case PaymentStatus.confirming:
        return CoinAlarmIcons.clock;
      case PaymentStatus.failed:
      case PaymentStatus.expired:
        return CoinAlarmIcons.errorCircle;
    }
  }

  String _getStatusLabel(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.confirmed:
        return 'subscription.paymentTile.completed'.tr();
      case PaymentStatus.pending:
        return 'subscription.paymentTile.pending'.tr();
      case PaymentStatus.confirming:
        return 'subscription.paymentTile.confirming'.tr();
      case PaymentStatus.failed:
        return 'subscription.paymentTile.failed'.tr();
      case PaymentStatus.expired:
        return 'subscription.paymentTile.expired'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final statusColor = _getStatusColor(payment.status, brightness);
    final statusIcon = _getStatusIcon(payment.status);
    final statusLabel = _getStatusLabel(payment.status);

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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (payment.subscription != null)
                      Text(
                        payment.subscription!.planName,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      )
                    else
                      Text(
                        'subscription.paymentTile.subscriptionPayment'.tr(),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    const Gap(4),
                    Text(
                      AppDateFormatting.formatDateMonthHourMinuteYear(
                        payment.createdAt,
                        locale: context.locale.toString(),
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                          ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${payment.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                  ),
                  const Gap(4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (payment.cryptoAmount != null &&
              payment.cryptoCurrency != null) ...[
            const Gap(16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor(brightness),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SvgIconWidget(
                    svgPath: CoinAlarmIcons.coinsStack,
                    size: 16,
                    color: AppColors.secondaryTextColor(brightness),
                  ),
                  const Gap(8),
                  Text(
                    '${payment.cryptoAmount!.toStringAsFixed(6)} ${payment.cryptoCurrency}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryTextColor(brightness),
                        ),
                  ),
                ],
              ),
            ),
          ],
          if (payment.transactionHash != null) ...[
            const Gap(8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor(brightness),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  SvgIconWidget(
                    svgPath: CoinAlarmIcons.hash,
                    size: 16,
                    color: AppColors.secondaryTextColor(brightness),
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      payment.transactionHash!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                            fontFamily: 'monospace',
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
