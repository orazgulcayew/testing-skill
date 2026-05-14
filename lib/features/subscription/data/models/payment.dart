class Payment {
  final String id;
  final String chargeId;
  final PaymentStatus status;
  final double amount;
  final String currency;
  final double? cryptoAmount;
  final String? cryptoCurrency;
  final String? transactionHash;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final PaymentSubscription? subscription;

  const Payment({
    required this.id,
    required this.chargeId,
    required this.status,
    required this.amount,
    required this.currency,
    this.cryptoAmount,
    this.cryptoCurrency,
    this.transactionHash,
    required this.createdAt,
    this.confirmedAt,
    this.subscription,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      chargeId: json['chargeId'] as String,
      status: PaymentStatus.fromString(json['status'] as String),
      amount: _parseDouble(json['amount']),
      currency: json['currency'] as String? ?? 'USD',
      cryptoAmount: json['cryptoAmount'] != null
          ? _parseDouble(json['cryptoAmount'])
          : null,
      cryptoCurrency: json['cryptoCurrency'] as String?,
      transactionHash: json['transactionHash'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      confirmedAt: json['confirmedAt'] != null
          ? DateTime.parse(json['confirmedAt'] as String)
          : null,
      subscription: json['subscription'] != null
          ? PaymentSubscription.fromJson(
              json['subscription'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chargeId': chargeId,
      'status': status.value,
      'amount': amount,
      'currency': currency,
      'cryptoAmount': cryptoAmount,
      'cryptoCurrency': cryptoCurrency,
      'transactionHash': transactionHash,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'subscription': subscription?.toJson(),
    };
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.parse(value);
    } else {
      return 0.0;
    }
  }

  bool get isCompleted => status == PaymentStatus.confirmed;
  bool get isPending => status == PaymentStatus.pending;
  bool get isFailed => status == PaymentStatus.failed;
  bool get isExpired => status == PaymentStatus.expired;
}

class PaymentSubscription {
  final String id;
  final String planId;
  final String planName;
  final String planSlug;
  final String status;

  const PaymentSubscription({
    required this.id,
    required this.planId,
    required this.planName,
    required this.planSlug,
    required this.status,
  });

  factory PaymentSubscription.fromJson(Map<String, dynamic> json) {
    return PaymentSubscription(
      id: json['id'] as String,
      planId: json['planId'] as String,
      planName: json['planName'] as String,
      planSlug: json['planSlug'] as String,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planId': planId,
      'planName': planName,
      'planSlug': planSlug,
      'status': status,
    };
  }
}

enum PaymentStatus {
  pending('pending'),
  confirming('confirming'),
  confirmed('confirmed'),
  failed('failed'),
  expired('expired');

  final String value;
  const PaymentStatus(this.value);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

