import 'package:coinalarm/core/api/api_response_model.dart';
import '../models/checkout_response.dart';
import '../models/payment.dart' hide PaymentStatus;
import '../models/payment_status.dart';
import '../models/plan.dart';
import '../models/subscription.dart';
import '../models/user_limits.dart';

abstract class SubscriptionRepository {
  Future<ApiResponse<List<Plan>>> getPlans();

  Future<ApiResponse<Plan>> getPlanBySlug(String slug);

  Future<ApiResponse<CurrentSubscriptionResponse>> getCurrentSubscription();

  Future<ApiResponse<UserLimits>> getUserLimits();

  Future<ApiResponse<CheckoutResponse>> createCheckout({
    required String planId,
    required String billingCycle,
  });

  Future<ApiResponse<PaymentStatus>> getPaymentStatus(String chargeId);

  Future<ApiResponse<List<Payment>>> getPaymentHistory({int? limit});

  Future<ApiResponse<Subscription>> cancelSubscription();

  Future<ApiResponse<Subscription>> scheduleDowngrade({
    required String planId,
    required String billingCycle,
  });

  Future<ApiResponse<Subscription>> cancelDowngrade();

  Future<ApiResponse<Subscription>> undoCancellation();
}

class CurrentSubscriptionResponse {
  final Subscription? subscription;
  final UserLimits limits;

  const CurrentSubscriptionResponse({
    this.subscription,
    required this.limits,
  });

  factory CurrentSubscriptionResponse.fromJson(Map<String, dynamic> json) {
    return CurrentSubscriptionResponse(
      subscription: json['subscription'] != null
          ? Subscription.fromJson(json['subscription'] as Map<String, dynamic>)
          : null,
      limits: UserLimits.fromJson(json['limits'] as Map<String, dynamic>),
    );
  }
}

