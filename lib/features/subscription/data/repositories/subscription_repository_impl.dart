import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/core/api/api_response_model.dart';

import '../models/checkout_response.dart';
import '../models/payment.dart' hide PaymentStatus;
import '../models/payment_status.dart';
import '../models/plan.dart';
import '../models/subscription.dart';
import '../models/user_limits.dart';
import 'subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final ApiClient apiClient;

  SubscriptionRepositoryImpl({required this.apiClient});

  @override
  Future<ApiResponse<List<Plan>>> getPlans() async {
    final response =
        await apiClient.get('/subscription/plans', fromJson: (json) {
      if (json is List) {
        return json
            .map((e) => Plan.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return <Plan>[];
    });

    return response;
  }

  @override
  Future<ApiResponse<Plan>> getPlanBySlug(String slug) async {
    final response = await apiClient.get('/subscription/plans/$slug',
        fromJson: (json) => Plan.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<CurrentSubscriptionResponse>>
      getCurrentSubscription() async {
    final response = await apiClient.get('/subscription/current',
        fromJson: (json) =>
            CurrentSubscriptionResponse.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<UserLimits>> getUserLimits() async {
    final response = await apiClient.get('/subscription/limits',
        fromJson: (json) => UserLimits.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<CheckoutResponse>> createCheckout({
    required String planId,
    required String billingCycle,
  }) async {
    final response = await apiClient.post('/subscription/checkout',
        data: {
          'planId': planId,
          'billingCycle': billingCycle,
        },
        fromJson: (json) =>
            CheckoutResponse.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<PaymentStatus>> getPaymentStatus(String chargeId) async {
    final response = await apiClient.get(
      '/subscription/payment-status/$chargeId',
      fromJson: (json) => PaymentStatus.fromJson(json as Map<String, dynamic>),
    );

    return response;
  }

  @override
  Future<ApiResponse<List<Payment>>> getPaymentHistory({int? limit}) async {
    final queryParams = limit != null ? '?limit=$limit' : '';
    final response = await apiClient.get(
      '/subscription/payments$queryParams',
      fromJson: (json) {
        if (json is List) {
          return json
              .map((e) => Payment.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return <Payment>[];
      },
    );

    return response;
  }

  @override
  Future<ApiResponse<Subscription>> cancelSubscription() async {
    final response = await apiClient.delete('/subscription/current',
        fromJson: (json) =>
            Subscription.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<Subscription>> scheduleDowngrade({
    required String planId,
    required String billingCycle,
  }) async {
    final response = await apiClient.post('/subscription/downgrade',
        data: {
          'planId': planId,
          'billingCycle': billingCycle,
        },
        fromJson: (json) =>
            Subscription.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<Subscription>> cancelDowngrade() async {
    final response = await apiClient.delete('/subscription/downgrade',
        fromJson: (json) =>
            Subscription.fromJson(json as Map<String, dynamic>));

    return response;
  }

  @override
  Future<ApiResponse<Subscription>> undoCancellation() async {
    final response = await apiClient.post('/subscription/cancel/undo',
        fromJson: (json) =>
            Subscription.fromJson(json as Map<String, dynamic>));

    return response;
  }
}
