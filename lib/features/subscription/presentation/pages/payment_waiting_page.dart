import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/payment_status.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class PaymentWaitingPage extends StatefulWidget {
  final String chargeId;

  const PaymentWaitingPage({
    super.key,
    required this.chargeId,
  });

  @override
  State<PaymentWaitingPage> createState() => _PaymentWaitingPageState();
}

class _PaymentWaitingPageState extends State<PaymentWaitingPage>
    with TickerProviderStateMixin {
  bool _hasNavigatedToSuccess = false;
  bool _paymentCompleted = false;

  @override
  void initState() {
    super.initState();

    context.read<SubscriptionBloc>().add(
          StartPaymentPolling(chargeId: widget.chargeId),
        );
  }

  @override
  void dispose() {
    context.read<SubscriptionBloc>().add(const StopPaymentPolling());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('subscription.paymentWaiting.title'.tr()),
      ),
      body: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          if (state is PaymentStatusUpdated) {
            final paymentStatus = state.paymentStatus;

            if (paymentStatus.isCompleted) {
              _paymentCompleted = true;
              context
                  .read<SubscriptionBloc>()
                  .add(const LoadCurrentSubscription());
            } else if (paymentStatus.isFailed || paymentStatus.isExpired) {
              _showFailureDialog(paymentStatus);
            }
          } else if (state is CurrentSubscriptionLoaded ||
              state is SubscriptionDataLoaded) {
            final subscription = state is CurrentSubscriptionLoaded
                ? state.subscription
                : (state as SubscriptionDataLoaded).subscription;
            if (_paymentCompleted && !_hasNavigatedToSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_hasNavigatedToSuccess) {
                  _navigateToSuccess(subscription);
                }
              });
            }
          } else if (state is SubscriptionError) {
            context.showSnackBar(
              message: state.message,
              type: SnackBarType.error,
            );
          }
        },
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildAnimatedIcon(),
                  const Gap(32),
                  Text(
                    'subscription.paymentWaiting.waitingTitle'.tr(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(16),
                  Text(
                    'subscription.paymentWaiting.waitingDescription'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryTextColor(
                            Theme.of(context).brightness,
                          ),
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon() {
    final brightness = Theme.of(context).brightness;
    final primaryColor = AppColors.successTextColor(brightness);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Rotating icon
        SvgIconWidget(
          svgPath: CoinAlarmIcons.receipt,
          size: 64,
          color: primaryColor,
        ),
        // Progress indicator
        SizedBox(
          width: 140,
          height: 140,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            backgroundColor: primaryColor.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(
              primaryColor.withValues(alpha: 0.3),
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToSuccess(Subscription? subscription) {
    if (_hasNavigatedToSuccess) return;
    _hasNavigatedToSuccess = true;
    context.pushReplacement('/subscription/success', extra: subscription);
  }

  void _showFailureDialog(PaymentStatus paymentStatus) {
    final router = GoRouter.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.isMobile ? double.infinity : 400,
          minWidth: context.isMobile ? double.infinity : 320,
        ),
        child: AlertDialog(
          title: Row(
            children: [
              const SvgIconWidget(
                  svgPath: CoinAlarmIcons.errorCircle,
                  color: Colors.red,
                  size: 32),
              const Gap(12),
              Text('subscription.paymentWaiting.paymentFailed'.tr()),
            ],
          ),
          content: Text(
            paymentStatus.isExpired
                ? 'The payment window has expired. Please create a new payment to continue.'
                : 'Your payment could not be processed. Please try again or contact support if the issue persists.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                router.go('/subscription');
              },
              child: Text('subscription.paymentWaiting.tryAgain'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
