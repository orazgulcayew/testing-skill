import 'package:equatable/equatable.dart';
import '../../data/models/payment.dart' hide PaymentStatus;
import '../../data/models/payment_status.dart';
import '../../data/models/plan.dart';
import '../../data/models/subscription.dart';
import '../../data/models/user_limits.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();

  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class PlansLoaded extends SubscriptionState {
  final List<Plan> plans;

  const PlansLoaded({required this.plans});

  @override
  List<Object?> get props => [plans];
}

class CurrentSubscriptionLoaded extends SubscriptionState {
  final Subscription? subscription;
  final UserLimits limits;

  const CurrentSubscriptionLoaded({
    this.subscription,
    required this.limits,
  });

  @override
  List<Object?> get props => [subscription, limits];
}

/// Combined state that holds both plans and subscription data
/// This is emitted when both data sources are loaded
class SubscriptionDataLoaded extends SubscriptionState {
  final List<Plan> plans;
  final Subscription? subscription;
  final UserLimits limits;
  final bool isLoadingCheckout;

  const SubscriptionDataLoaded({
    required this.plans,
    this.subscription,
    required this.limits,
    this.isLoadingCheckout = false,
  });

  SubscriptionDataLoaded copyWith({
    List<Plan>? plans,
    Subscription? subscription,
    UserLimits? limits,
    bool? isLoadingCheckout,
    bool clearSubscription = false,
  }) {
    return SubscriptionDataLoaded(
      plans: plans ?? this.plans,
      subscription: clearSubscription ? null : (subscription ?? this.subscription),
      limits: limits ?? this.limits,
      isLoadingCheckout: isLoadingCheckout ?? this.isLoadingCheckout,
    );
  }

  @override
  List<Object?> get props => [plans, subscription, limits, isLoadingCheckout];
}

class CheckoutCreated extends SubscriptionState {
  final String checkoutUrl;
  final String chargeId;

  const CheckoutCreated({
    required this.checkoutUrl,
    required this.chargeId,
  });

  @override
  List<Object?> get props => [checkoutUrl, chargeId];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PaymentStatusUpdated extends SubscriptionState {
  final PaymentStatus paymentStatus;

  const PaymentStatusUpdated({required this.paymentStatus});

  @override
  List<Object?> get props => [paymentStatus];
}

class PaymentPollingStarted extends SubscriptionState {
  final String chargeId;

  const PaymentPollingStarted({required this.chargeId});

  @override
  List<Object?> get props => [chargeId];
}

class PaymentPollingStopped extends SubscriptionState {
  const PaymentPollingStopped();
}

class PaymentHistoryLoaded extends SubscriptionState {
  final List<Payment> payments;

  const PaymentHistoryLoaded({required this.payments});

  @override
  List<Object?> get props => [payments];
}

