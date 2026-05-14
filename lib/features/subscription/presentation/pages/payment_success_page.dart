import 'dart:async';
import 'dart:math' as math;

import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/subscription/data/models/subscription.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class PaymentSuccessPage extends StatefulWidget {
  final Subscription? subscription;

  const PaymentSuccessPage({
    super.key,
    this.subscription,
  });

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotationController;
  late AnimationController _particleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _fadeAnimation;
  Timer? _pollingTimer;
  late final SubscriptionBloc _subscriptionBloc;
  String? _chargeId;
  Subscription? _currentSubscription;

  @override
  void initState() {
    super.initState();

    _subscriptionBloc = getIt<SubscriptionBloc>();
    _currentSubscription = widget.subscription;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uri = GoRouterState.of(context).uri;
      _chargeId = uri.queryParameters['chargeId'];

      if (_chargeId != null) {
        _startPolling();
      } else if (_currentSubscription == null) {
        _subscriptionBloc.add(const LoadCurrentSubscription());
      }
    });

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_scaleController);

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOut,
    ));

    _scaleController.forward();
  }

  void _startPolling() {
    if (_chargeId == null) return;

    _subscriptionBloc.add(StartPaymentPolling(chargeId: _chargeId!));

    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _subscriptionBloc.add(CheckPaymentStatus(chargeId: _chargeId!));
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _scaleController.dispose();
    _rotationController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primaryColor = AppColors.selectedItemColor(brightness);

    return BlocProvider.value(
      value: _subscriptionBloc,
      child: BlocListener<SubscriptionBloc, SubscriptionState>(
        listener: (context, state) {
          if (state is PaymentStatusUpdated) {
            if (state.paymentStatus.isCompleted) {
              _pollingTimer?.cancel();
              _subscriptionBloc.add(const LoadCurrentSubscription());
            }
          } else if (state is CurrentSubscriptionLoaded) {
            if (state.subscription != null && mounted) {
              setState(() {
                _currentSubscription = state.subscription;
              });
            }
          }
        },
        child: Scaffold(
          body: ResponsiveLayout(
            mobile: _buildMobileLayout(context, primaryColor),
            tablet: _buildTabletLayout(context, primaryColor),
            desktop: _buildDesktopLayout(context, primaryColor),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, Color primaryColor) {
    return Center(child: _buildContent(context, primaryColor));
  }

  Widget _buildTabletLayout(BuildContext context, Color primaryColor) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: _buildContent(context, primaryColor),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, Color primaryColor) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: _buildContent(context, primaryColor),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color primaryColor) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Gap(60),
          _buildSuccessIcon(primaryColor),
          const Gap(40),
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                Text(
                  'subscription.paymentSuccess.title'.tr(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 32,
                      ),
                  textAlign: TextAlign.center,
                ),
                const Gap(16),
                Text(
                  'subscription.paymentSuccess.description'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.secondaryTextColor(
                          Theme.of(context).brightness,
                        ),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const Gap(48),
          if (_currentSubscription != null) _buildSubscriptionInfo(context),
          const Gap(48),
          _buildActionButtons(context, primaryColor),
          const Gap(32),
        ],
      ),
    );
  }

  Widget _buildSuccessIcon(Color primaryColor) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            return Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      primaryColor.withValues(alpha: 0.2),
                      primaryColor.withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor,
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: SvgIconWidget(
              svgPath: CoinAlarmIcons.check,
              color: AppColors.neutralColor100(Theme.of(context).brightness),
              size: 60,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionInfo(BuildContext context) {
    final subscription = _currentSubscription!;
    final brightness = Theme.of(context).brightness;

    return Container(
      padding: context.responsivePadding(
        mobile: const EdgeInsets.all(12),
        tablet: const EdgeInsets.all(24),
        desktop: const EdgeInsets.all(24),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      AppColors.selectedItemColor(brightness).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgIconWidget(
                  svgPath: CoinAlarmIcons.crown,
                  color: AppColors.selectedItemColor(brightness),
                  size: 24,
                ),
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscription.plan?.name ??
                          'subscription.paymentSuccess.proPlanFallback'.tr(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Gap(4),
                    Text(
                      'subscription.paymentSuccess.activeUntil'.tr(namedArgs: {
                        'date': AppDateFormatting.formatDateDayMonthYear(
                          subscription.endDate,
                          locale: context.locale.toString(),
                        ),
                      }),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Color primaryColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!context.isMobile) ...[
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => context.go('/subscription'),
                child: Text(
                    'subscription.paymentSuccess.subscriptionDetails'.tr()),
              ),
            ),
          ),
          const Gap(16),
        ],
        Expanded(
          child: FilledButton(
            onPressed: () => context.go('/home'),
            child: Text(
              'subscription.paymentSuccess.goToHome'.tr(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
