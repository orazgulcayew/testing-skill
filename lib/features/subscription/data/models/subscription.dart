import 'plan.dart';

class Subscription {
  final String id;
  final String userId;
  final String planId;
  final SubscriptionStatus status;
  final BillingCycle billingCycle;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? gracePeriodEnd;
  final bool autoRenew;
  final DateTime? cancelledAt;
  final String? paymentProvider;
  final String? paymentChargeId;
  final String? transactionHash;
  final DateTime? lastPaymentDate;
  final double? lastPaymentAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Plan? plan;
  final String? pendingPlanId;

  const Subscription({
    required this.id,
    required this.userId,
    required this.planId,
    required this.status,
    required this.billingCycle,
    required this.startDate,
    required this.endDate,
    this.gracePeriodEnd,
    required this.autoRenew,
    this.cancelledAt,
    this.paymentProvider,
    this.paymentChargeId,
    this.transactionHash,
    this.lastPaymentDate,
    this.lastPaymentAmount,
    required this.createdAt,
    required this.updatedAt,
    this.plan,
    this.pendingPlanId,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      userId: json['userId'] as String,
      planId: json['planId'] as String,
      status: SubscriptionStatus.fromString(json['status'] as String),
      billingCycle: BillingCycle.fromString(json['billingCycle'] as String),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      gracePeriodEnd: json['gracePeriodEnd'] != null
          ? DateTime.parse(json['gracePeriodEnd'] as String)
          : null,
      autoRenew: json['autoRenew'] as bool,
      cancelledAt: json['cancelledAt'] != null
          ? DateTime.parse(json['cancelledAt'] as String)
          : null,
      paymentProvider: json['paymentProvider'] as String?,
      paymentChargeId: json['paymentChargeId'] as String?,
      transactionHash: json['transactionHash'] as String?,
      lastPaymentDate: json['lastPaymentDate'] != null
          ? DateTime.parse(json['lastPaymentDate'] as String)
          : null,
      lastPaymentAmount: json['lastPaymentAmount'] != null
          ? _parsePrice(json['lastPaymentAmount'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      plan: json['plan'] != null
          ? Plan.fromJson(json['plan'] as Map<String, dynamic>)
          : null,
      pendingPlanId: json['pendingPlanId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'planId': planId,
      'status': status.value,
      'billingCycle': billingCycle.value,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'gracePeriodEnd': gracePeriodEnd?.toIso8601String(),
      'autoRenew': autoRenew,
      'cancelledAt': cancelledAt?.toIso8601String(),
      'paymentProvider': paymentProvider,
      'paymentChargeId': paymentChargeId,
      'transactionHash': transactionHash,
      'lastPaymentDate': lastPaymentDate?.toIso8601String(),
      'lastPaymentAmount': lastPaymentAmount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'plan': plan?.toJson(),
      'pendingPlanId': pendingPlanId,
    };
  }

  bool get isActive => status == SubscriptionStatus.active;
  bool get isExpired => status == SubscriptionStatus.expired;
  bool get isCancelled => status == SubscriptionStatus.cancelled;
  bool get isInGracePeriod => status == SubscriptionStatus.gracePeriod;
  bool get isSuspended => status == SubscriptionStatus.suspended;

  static double _parsePrice(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.parse(value);
    } else {
      return 0.0;
    }
  }
}

enum SubscriptionStatus {
  active('ACTIVE'),
  gracePeriod('GRACE_PERIOD'),
  suspended('SUSPENDED'),
  expired('EXPIRED'),
  cancelled('CANCELLED');

  final String value;
  const SubscriptionStatus(this.value);

  static SubscriptionStatus fromString(String value) {
    return SubscriptionStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SubscriptionStatus.expired,
    );
  }
}

enum BillingCycle {
  monthly('MONTHLY'),
  yearly('YEARLY');

  final String value;
  const BillingCycle(this.value);

  static BillingCycle fromString(String value) {
    return BillingCycle.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BillingCycle.monthly,
    );
  }
}

