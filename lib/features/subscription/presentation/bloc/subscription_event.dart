import 'package:equatable/equatable.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();

  @override
  List<Object?> get props => [];
}

class LoadPlans extends SubscriptionEvent {
  const LoadPlans();
}

class LoadCurrentSubscription extends SubscriptionEvent {
  const LoadCurrentSubscription();
}

/// Load both plans and subscription in parallel for better UX
class LoadSubscriptionPageData extends SubscriptionEvent {
  const LoadSubscriptionPageData();
}

class LoadUserLimits extends SubscriptionEvent {
  const LoadUserLimits();
}

class CreateCheckout extends SubscriptionEvent {
  final String planId;
  final String billingCycle;

  const CreateCheckout({
    required this.planId,
    required this.billingCycle,
  });

  @override
  List<Object?> get props => [planId, billingCycle];
}

class CancelSubscription extends SubscriptionEvent {
  const CancelSubscription();
}

class ScheduleDowngrade extends SubscriptionEvent {
  final String planId;
  final String billingCycle;

  const ScheduleDowngrade({
    required this.planId,
    required this.billingCycle,
  });

  @override
  List<Object?> get props => [planId, billingCycle];
}

class CancelDowngrade extends SubscriptionEvent {
  const CancelDowngrade();
}

class UndoCancellation extends SubscriptionEvent {
  const UndoCancellation();
}

class CheckPaymentStatus extends SubscriptionEvent {
  final String chargeId;

  const CheckPaymentStatus({required this.chargeId});

  @override
  List<Object?> get props => [chargeId];
}

class StartPaymentPolling extends SubscriptionEvent {
  final String chargeId;

  const StartPaymentPolling({required this.chargeId});

  @override
  List<Object?> get props => [chargeId];
}

class StopPaymentPolling extends SubscriptionEvent {
  const StopPaymentPolling();
}

class LoadPaymentHistory extends SubscriptionEvent {
  final int? limit;

  const LoadPaymentHistory({this.limit});

  @override
  List<Object?> get props => [limit];
}

