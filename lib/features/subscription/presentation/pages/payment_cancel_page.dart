import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class PaymentCancelPage extends StatelessWidget {
  const PaymentCancelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('subscription.paymentCancel.title'.tr()),
      ),
      body: ResponsiveLayout(
        mobile: _buildContent(context, brightness),
        tablet: _buildContent(context, brightness),
        desktop: _buildContent(context, brightness),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Brightness brightness) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cancel_outlined,
              size: 64,
              color: AppColors.errorColor(brightness),
            ),
            const Gap(24),
            Text(
              'subscription.paymentCancel.title'.tr(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTextColor(brightness),
                  ),
              textAlign: TextAlign.center,
            ),
            const Gap(16),
            Text(
              'subscription.paymentCancel.message'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryTextColor(brightness),
                  ),
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            FilledButton(
              onPressed: () => context.go('/subscription'),
              child: Text('subscription.paymentCancel.backToSubscription'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
