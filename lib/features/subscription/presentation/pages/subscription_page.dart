import 'dart:io';

import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/states_widgets.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/subscription/data/models/plan.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:coinalarm/features/subscription/presentation/pages/plan_badge.dart';
import 'package:coinalarm/features/subscription/presentation/widgets/modern_billing_toggle.dart';
import 'package:coinalarm/features/subscription/presentation/widgets/modern_plan_card.dart';
import 'package:coinalarm/features/subscription/presentation/widgets/subscription_usage_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  bool _isMonthly = true;
  late final SubscriptionBloc _subscriptionBloc;

  @override
  void initState() {
    super.initState();
    _subscriptionBloc = getIt<SubscriptionBloc>();
    _subscriptionBloc.add(const LoadSubscriptionPageData());
  }

  @override
  void dispose() {
    _subscriptionBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _subscriptionBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text('subscription.page.title'.tr()),
          actions: [
            if (!context.isDesktop)
              IconButton(
                onPressed: () => context.push('/subscription/payments'),
                icon: SvgIconWidget(
                  svgPath: CoinAlarmIcons.history,
                  color: AppColors.primaryTextColor(
                    Theme.of(context).brightness,
                  ),
                ),
                tooltip: 'subscription.page.paymentHistoryTooltip'.tr(),
              ),
            const Gap(8)
          ],
        ),
        body: ResponsiveLayout(
          mobile: _buildContent(context, isMobile: true),
          tablet: _buildContent(context, isTablet: true),
          desktop: _buildContent(context, isDesktop: true),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    bool isMobile = false,
    bool isTablet = false,
    bool isDesktop = false,
  }) {
    return BlocListener<SubscriptionBloc, SubscriptionState>(
      listener: (context, state) {
        if (state is CheckoutCreated) {
          _launchCheckoutUrl(state.checkoutUrl, state.chargeId);
        } else if (state is SubscriptionError) {
          context.showSnackBar(
            message: state.message,
            type: SnackBarType.error,
          );
        } else if (state is SubscriptionDataLoaded &&
            state.subscription != null) {
          final previousState = _subscriptionBloc.state;
          if (previousState is PaymentStatusUpdated) {
            if (previousState.paymentStatus.isCompleted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && state.subscription != null) {
                  context.pushReplacement(
                    '/subscription/success',
                    extra: state.subscription!,
                  );
                }
              });
            }
          }
        }
      },
      child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
        builder: (context, state) {
          if (state is SubscriptionLoading) {
            return _buildLoadingState(context);
          } else if (state is SubscriptionDataLoaded) {
            return _buildLoadedContent(
              context,
              state,
              isMobile: isMobile,
              isTablet: isTablet,
              isDesktop: isDesktop,
            );
          } else if (state is SubscriptionError) {
            return _buildErrorState(context, state.message);
          }
          return _buildLoadingState(context);
        },
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildLoadedContent(
    BuildContext context,
    SubscriptionDataLoaded state, {
    bool isMobile = false,
    bool isTablet = false,
    bool isDesktop = false,
  }) {
    const maxWidth = 960.0;
    final horizontalPadding = isMobile ? 24.0 : 24.0;
    const verticalPadding = 48.0;

    final brightness = Theme.of(context).brightness;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: context.isMobile
              ? null
              : EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(32),
              Padding(
                padding: context.isMobile
                    ? const EdgeInsets.symmetric(horizontal: 16)
                    : const EdgeInsets.all(0),
                child: _buildActionsSection(context, state),
              ),
              if (state.subscription?.pendingPlanId != null) ...[
                const Gap(24),
                Padding(
                  padding: context.isMobile
                      ? const EdgeInsets.symmetric(horizontal: 16)
                      : const EdgeInsets.all(0),
                  child: _buildDowngradeBanner(context, state),
                ),
              ],
              const Gap(48),
              Text(
                'subscription.page.chooseYourPlan'.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 28,
                      color: AppColors.primaryTextColor(brightness),
                    ),
              ),
              const Gap(6),
              Text(
                'subscription.page.upgradeOrDowngradeAnyTime'.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: AppColors.secondaryTextColor(brightness),
                    ),
              ),
              const Gap(20),
              _buildBillingSection(context, state),
              const Gap(12),
              Text(
                'subscription.page.saveUpTo100AnnualBilling'.tr(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryTextColor(brightness),
                    ),
              ),
              const Gap(24),
              _buildPlansSection(context, state, isMobile: isMobile),
              const Gap(16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillingSection(
    BuildContext context,
    SubscriptionDataLoaded state,
  ) {
    return ModernBillingToggle(
      isMonthly: _isMonthly,
      onChanged: (isMonthly) {
        setState(() {
          _isMonthly = isMonthly;
        });
      },
    );
  }

  Widget _buildPlansSection(
    BuildContext context,
    SubscriptionDataLoaded state, {
    bool isMobile = false,
  }) {
    const planMinWidth = 250.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final planWidth = width / state.plans.length - 12;

        if (planWidth < planMinWidth) {
          return SizedBox(
            height: 440,
            child: PageView.builder(
              scrollDirection: Axis.horizontal,
              controller: PageController(initialPage: 1, viewportFraction: 0.8),
              pageSnapping:
                  kIsWeb ? false : (Platform.isAndroid || Platform.isIOS),
              itemCount: state.plans.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ModernPlanCard(
                  plan: state.plans[index],
                  isMonthly: _isMonthly,
                  onExtend: () => _handleExtendSubscription(
                    context,
                    state.subscription!,
                    isCurrentPlan: false,
                  ),
                  isCurrentPlan: _isCurrentPlan(state.plans[index].id, state),
                  isFeatured:
                      _isFeaturedPlan(state.plans[index], index, state.plans),
                  onSubscribe: _isCurrentPlan(state.plans[index].id, state)
                      ? null
                      : () => _handleSubscribe(context, state.plans[index].id),
                ),
              ),
            ),
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < state.plans.length; i++)
                Container(
                  width: planWidth,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  child: ModernPlanCard(
                    plan: state.plans[i],
                    isMonthly: _isMonthly,
                    onExtend: () => _handleExtendSubscription(
                        context, state.subscription!,
                        isCurrentPlan: false),
                    isCurrentPlan: _isCurrentPlan(state.plans[i].id, state),
                    isFeatured: _isFeaturedPlan(state.plans[i], i, state.plans),
                    onSubscribe: _isCurrentPlan(state.plans[i].id, state)
                        ? null
                        : () => _handleSubscribe(context, state.plans[i].id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  bool _isFeaturedPlan(Plan plan, int index, List<Plan> plans) {
    if (plan.slug.toLowerCase().contains('premium')) return true;
    return plans.length >= 2 && index == 1;
  }

  Widget _buildActionsSection(
    BuildContext context,
    SubscriptionDataLoaded state,
  ) {
    final brightness = Theme.of(context).brightness;
    final hasActiveSubscription = state.subscription != null &&
        (state.subscription!.isActive || state.subscription!.isInGracePeriod);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardColor(brightness),
        border: Border.all(color: AppColors.dividerColor(brightness)),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'subscription.page.manageSubscription'.tr().toUpperCase(),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(letterSpacing: 0.8),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: SubscriptionUsageCard(limits: state.limits),
          ),
          const Gap(24),
          const Divider(height: 1),
          _ActionRow(
            title: 'subscription.page.currentPlan'.tr(),
            description: state.subscription?.endDate != null
                ? 'subscription.page.nextRenewal'.tr(namedArgs: {
                    'date': AppDateFormatting.formatDateDayMonthYear(
                      state.subscription!.endDate,
                      locale: context.locale.toString(),
                    )
                  })
                : 'subscription.page.noActiveSubscription'.tr(),
            buttonLabel: state.subscription?.plan?.name ??
                'subscription.page.freePlan'.tr(),
            isLabel: true,
            isFree: state.subscription?.plan == null,
            onTap: () {},
          ),
          const Divider(height: 1),
          if (hasActiveSubscription) ...[
            _ActionRow(
              title: 'subscription.page.extendSubscription'.tr(),
              description: 'subscription.page.extendDescription'.tr(),
              buttonLabel: 'subscription.page.extendButton'.tr(),
              isPrimary: true,
              onTap: () => _handleExtendSubscription(
                context,
                state.subscription!,
                isCurrentPlan: true,
              ),
            ),
            const Divider(height: 1),
          ],
          _ActionRow(
            title: 'subscription.page.paymentHistoryTitle'.tr(),
            description: 'subscription.page.viewPastInvoices'.tr(),
            buttonLabel: 'subscription.page.viewHistory'.tr(),
            isPrimary: false,
            isDanger: false,
            onTap: () => context.push('/subscription/payments'),
          ),
          if (state.subscription != null) ...[
            const Divider(height: 1),
            if (state.subscription!.cancelledAt == null &&
                hasActiveSubscription)
              _ActionRow(
                title: 'subscription.page.cancelSubscription'.tr(),
                description: 'subscription.page.cancelPlanDescription'.tr(),
                buttonLabel: 'subscription.page.cancelPlan'.tr(),
                isPrimary: false,
                isDanger: true,
                onTap: () => _showCancelDialog(context, state.subscription!),
              )
            else if (state.subscription!.cancelledAt != null)
              _ActionRow(
                title: 'subscription.page.undoCancellation'.tr(),
                description:
                    'subscription.page.undoCancellationDescription'.tr(),
                buttonLabel: 'subscription.page.undoCancellation'.tr(),
                isPrimary: true,
                isDanger: false,
                onTap: () => _handleUndoCancellation(context),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return ErrorStateWidget(
      onRetry: () {
        _subscriptionBloc.add(const LoadSubscriptionPageData());
      },
      message: message,
      title: 'subscription.page.errorLoadingSubscription'.tr(),
    );
  }

  bool _isCurrentPlan(String planId, SubscriptionDataLoaded state) {
    return state.subscription?.planId == planId;
  }

  void _handleSubscribe(BuildContext context, String planId) {
    final billingCycle = _isMonthly ? 'MONTHLY' : 'YEARLY';
    final currentState = _subscriptionBloc.state;

    if (currentState is SubscriptionDataLoaded &&
        currentState.subscription != null) {
      final currentPlanId = currentState.subscription!.planId;
      final isHigherTier =
          _isHigherTierPlan(planId, currentPlanId, currentState.plans);

      if (isHigherTier) {
        _subscriptionBloc.add(
          CreateCheckout(
            planId: planId,
            billingCycle: billingCycle,
          ),
        );
      } else {
        final targetPlan = currentState.plans.firstWhere((p) => p.id == planId);
        _showDowngradeDialog(
          context,
          currentState.subscription!,
          targetPlan,
        );
      }
    } else {
      _subscriptionBloc.add(
        CreateCheckout(
          planId: planId,
          billingCycle: billingCycle,
        ),
      );
    }
  }

  bool _isHigherTierPlan(String planId1, String planId2, List<Plan> plans) {
    final plan1 = plans.firstWhere((p) => p.id == planId1);
    final plan2 = plans.firstWhere((p) => p.id == planId2);

    final price1 = _isMonthly ? plan1.priceMonthly : plan1.priceYearly;
    final price2 = _isMonthly ? plan2.priceMonthly : plan2.priceYearly;

    return price1 > price2;
  }

  void _handleUndoCancellation(BuildContext context) {
    _subscriptionBloc.add(const UndoCancellation());
  }

  void _handleExtendSubscription(
    BuildContext context,
    Subscription subscription, {
    required bool isCurrentPlan,
  }) {
    final billingCycle = !isCurrentPlan
        ? _isMonthly
            ? 'MONTHLY'
            : 'YEARLY'
        : subscription.billingCycle.value;
    _subscriptionBloc.add(
      CreateCheckout(
        planId: subscription.planId,
        billingCycle: billingCycle,
      ),
    );
  }

  Future<void> _launchCheckoutUrl(String url, String chargeId) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (mounted) {
        context.push(
          '/subscription/waiting?chargeId=${Uri.encodeComponent(chargeId)}',
        );
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(
          message:
              'subscription.page.couldNotLaunchUrl'.tr(namedArgs: {'url': url}),
          type: SnackBarType.error,
        );
      }
    }
  }

  Widget _buildDowngradeBanner(
    BuildContext context,
    SubscriptionDataLoaded state,
  ) {
    final brightness = Theme.of(context).brightness;
    final subscription = state.subscription!;
    final pendingPlan = state.plans.firstWhere(
      (p) => p.id == subscription.pendingPlanId,
      orElse: () => state.plans.first,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardColor(brightness),
        border: Border.all(color: AppColors.dividerColor(brightness)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.warning,
            size: 24,
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'subscription.page.downgradingBanner'.tr(namedArgs: {
                    'plan': pendingPlan.name,
                    'date': AppDateFormatting.formatDateDayMonthYear(
                      subscription.endDate,
                      locale: context.locale.toString(),
                    ),
                  }),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primaryTextColor(brightness),
                      ),
                ),
              ],
            ),
          ),
          const Gap(12),
          TextButton(
            onPressed: () {
              _subscriptionBloc.add(const CancelDowngrade());
            },
            child: Text('subscription.page.cancelDowngrade'.tr()),
          ),
        ],
      ),
    );
  }

  void _showDowngradeDialog(
    BuildContext context,
    Subscription subscription,
    Plan targetPlan,
  ) {
    final isMobile = context.isMobile;
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final billingCycle = _isMonthly ? 'MONTHLY' : 'YEARLY';
    final targetPrice =
        _isMonthly ? targetPlan.priceMonthly : targetPlan.priceYearly;

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding:
            isMobile ? const EdgeInsets.symmetric(horizontal: 24) : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 600,
            minWidth: isMobile ? double.infinity : 480,
          ),
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(8),
              Text(
                'subscription.page.downgradeSubscription'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryTextColor(brightness),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'subscription.page.downgradeDialogMessage'.tr(namedArgs: {
                  'date': AppDateFormatting.formatDateDayMonthYear(
                    subscription.endDate,
                    locale: context.locale.toString(),
                  ),
                  'plan': targetPlan.name,
                  'price':
                      '${targetPrice.toStringAsFixed(2)}\$/${billingCycle.toLowerCase()}',
                }),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryTextColor(brightness),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text('subscription.page.keep'.tr()),
                  ),
                  const Gap(8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      final billingCycle = _isMonthly ? 'MONTHLY' : 'YEARLY';
                      _subscriptionBloc.add(
                        ScheduleDowngrade(
                          planId: targetPlan.id,
                          billingCycle: billingCycle,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: Text('subscription.page.downgradeButton'.tr()),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, Subscription subscription) {
    if (subscription.cancelledAt != null) {
      context.showSnackBar(
        message: 'subscription.page.alreadyCancelledMessage'.tr(namedArgs: {
          'date': AppDateFormatting.formatDateDayMonthYear(
            subscription.endDate,
            locale: context.locale.toString(),
          ),
        }),
        type: SnackBarType.default_,
      );
      return;
    }
    final isMobile = context.isMobile;
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding:
            isMobile ? const EdgeInsets.symmetric(horizontal: 24) : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isMobile ? double.infinity : 600,
            minWidth: isMobile ? double.infinity : 480,
          ),
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(8),
              Text(
                'subscription.page.cancelSubscription'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryTextColor(brightness),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'subscription.page.cancelDialogMessage'.tr(namedArgs: {
                  'date': AppDateFormatting.formatDateDayMonthYear(
                    subscription.endDate,
                    locale: context.locale.toString(),
                  ),
                }),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryTextColor(brightness),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text('subscription.page.keep'.tr()),
                  ),
                  const Gap(8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _subscriptionBloc.add(const CancelSubscription());
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      // foregroundColor: AppColors.neutral100,
                    ),
                    child: Text('subscription.paymentWaiting.cancel'.tr()),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String title;
  final String description;
  final String buttonLabel;
  final bool isPrimary;
  final bool isDanger;
  final bool isLabel;
  final bool isFree;
  final VoidCallback onTap;

  const _ActionRow({
    required this.title,
    required this.description,
    required this.buttonLabel,
    this.isPrimary = false,
    this.isDanger = false,
    required this.onTap,
    this.isLabel = false,
    this.isFree = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryTextColor(brightness),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryTextColor(brightness),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (isLabel) ...[
            PlanBadge(
              planName: buttonLabel,
              isFree: isFree,
            ),
          ] else ...[
            isPrimary
                ? FilledButton(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: const Size(90, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: isDanger
                          ? BorderSide(
                              color: AppColors.errorColor(brightness)
                                  .withValues(alpha: 0.25),
                            )
                          : null,
                      foregroundColor: isDanger
                          ? AppColors.errorColor(brightness)
                          : AppColors.primaryTextColor(brightness),
                    ),
                    child: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ],
        ],
      ),
    );
  }
}
