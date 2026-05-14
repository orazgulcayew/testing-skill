class PlanLimit {
  final String id;
  final String planId;
  final LimitType limitType;
  final int limitValue;
  final bool isUnlimited;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PlanLimit({
    required this.id,
    required this.planId,
    required this.limitType,
    required this.limitValue,
    required this.isUnlimited,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlanLimit.fromJson(Map<String, dynamic> json) {
    return PlanLimit(
      id: json['id'] as String,
      planId: json['planId'] as String,
      limitType: LimitType.fromString(json['limitType'] as String),
      limitValue: _parseInt(json['limitValue']),
      isUnlimited: json['isUnlimited'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    } else if (value is num) {
      return value.toInt();
    } else if (value is String) {
      return int.parse(value);
    } else {
      return 0;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planId': planId,
      'limitType': limitType.value,
      'limitValue': limitValue,
      'isUnlimited': isUnlimited,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

enum LimitType {
  alarms('ALARMS'),
  watchlists('WATCHLISTS'),
  tickersPerWatchlist('TICKERS_PER_WATCHLIST'),
  drawings('DRAWINGS'),
  indicators('INDICATORS');

  final String value;
  const LimitType(this.value);

  static LimitType fromString(String value) {
    return LimitType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => LimitType.alarms,
    );
  }
}

