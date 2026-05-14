import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/states_widgets.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:coinalarm/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:coinalarm/features/subscription/presentation/widgets/payment_history_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class PaymentHistoryPage extends StatefulWidget {
  const PaymentHistoryPage({super.key});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  late final SubscriptionBloc _subscriptionBloc;

  @override
  void initState() {
    super.initState();
    _subscriptionBloc = getIt<SubscriptionBloc>()
      ..add(const LoadPaymentHistory());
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
          title: Text('subscription.paymentHistory.title'.tr()),
        ),
        body: ResponsiveLayout(
          mobile: _buildMobileLayout(context),
          tablet: _buildTabletLayout(context),
          desktop: _buildDesktopLayout(context),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return _buildContent(context);
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return BlocBuilder<SubscriptionBloc, SubscriptionState>(
      builder: (context, state) {
        if (state is PaymentHistoryLoaded) {
          if (state.payments.isEmpty) {
            return EmptyStateWidget(
              title: 'subscription.paymentHistory.emptyStateTitle'.tr(),
              description:
                  'subscription.paymentHistory.emptyStateDescription'.tr(),
              iconPath: CoinAlarmIcons.receipt,
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryColorInverse(Theme.of(context).brightness),
            onRefresh: () async {
              _subscriptionBloc.add(const LoadPaymentHistory());
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.payments.length,
              separatorBuilder: (context, index) => const Gap(12),
              itemBuilder: (context, index) => PaymentHistoryTile(
                payment: state.payments[index],
              ),
            ),
          );
        } else if (state is SubscriptionLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is SubscriptionError) {
          return ErrorStateWidget(
            title: 'Failed to load payments',
            message: state.message,
            onRetry: () {
              _subscriptionBloc.add(const LoadPaymentHistory());
            },
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
