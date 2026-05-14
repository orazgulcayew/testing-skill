import 'plan.dart';
import 'subscription.dart';

enum PaymentStatusEnum {
  pending('pending'),
  confirming('confirming'),
  confirmed('confirmed'),
  failed('failed'),
  expired('expired');

  final String value;
  const PaymentStatusEnum(this.value);

  static PaymentStatusEnum fromString(String value) {
    return PaymentStatusEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatusEnum.pending,
    );
  }
}

class PaymentStatus {
  final PaymentStatusEnum status;
  final String chargeId;
  final double amount;
  final String currency;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final PaymentStatusSubscription? subscription;

  const PaymentStatus({
    required this.status,
    required this.chargeId,
    required this.amount,
    required this.currency,
    required this.createdAt,
    this.confirmedAt,
    this.subscription,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    return PaymentStatus(
      status: PaymentStatusEnum.fromString(json['status'] as String),
      chargeId: json['chargeId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      createdAt: DateTime.parse(json['createdAt'] as String),
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.parse(json['confirmedAt'] as String)
          : null,
      subscription: json['subscription'] != null
          ? PaymentStatusSubscription.fromJson(
              json['subscription'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.value,
      'chargeId': chargeId,
      'amount': amount,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'subscription': subscription?.toJson(),
    };
  }

  bool get isPending => status == PaymentStatusEnum.pending;
  bool get isConfirming => status == PaymentStatusEnum.confirming;
  bool get isConfirmed => status == PaymentStatusEnum.confirmed;
  bool get isFailed => status == PaymentStatusEnum.failed;
  bool get isExpired => status == PaymentStatusEnum.expired;
  bool get isCompleted => isConfirmed && subscription != null;
}

class PaymentStatusSubscription {
  final String id;
  final String planId;
  final Plan? plan;
  final SubscriptionStatus status;
  final DateTime endDate;

  const PaymentStatusSubscription({
    required this.id,
    required this.planId,
    this.plan,
    required this.status,
    required this.endDate,
  });

  factory PaymentStatusSubscription.fromJson(Map<String, dynamic> json) {
    return PaymentStatusSubscription(
      id: json['id'] as String,
      planId: json['planId'] as String,
      plan: json['plan'] != null
          ? Plan.fromJson(json['plan'] as Map<String, dynamic>)
          : null,
      status: SubscriptionStatus.fromString(json['status'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planId': planId,
      'plan': plan?.toJson(),
      'status': status.value,
      'endDate': endDate.toIso8601String(),
    };
  }
}


