import 'plan_limit.dart';

class UserLimits {
  final Map<LimitType, LimitInfo> limits;

  const UserLimits({
    required this.limits,
  });

  factory UserLimits.fromJson(Map<String, dynamic> json) {
    final limitsMap = <LimitType, LimitInfo>{};

    json.forEach((key, value) {
      final limitType = LimitType.fromString(key);
      limitsMap[limitType] = LimitInfo.fromJson(value as Map<String, dynamic>);
    });

    return UserLimits(limits: limitsMap);
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    limits.forEach((key, value) {
      map[key.value] = value.toJson();
    });
    return map;
  }

  LimitInfo? getLimit(LimitType type) => limits[type];

  int getCurrentUsage(LimitType type) => limits[type]?.current ?? 0;
  int getLimitValue(LimitType type) => limits[type]?.limit ?? 0;
  bool isUnlimited(LimitType type) => limits[type]?.isUnlimited ?? false;
}

class LimitInfo {
  final int current;
  final int limit;
  final bool isUnlimited;

  const LimitInfo({
    required this.current,
    required this.limit,
    required this.isUnlimited,
  });

  factory LimitInfo.fromJson(Map<String, dynamic> json) {
    return LimitInfo(
      current: _parseInt(json['current']),
      limit: _parseInt(json['limit']),
      isUnlimited: json['isUnlimited'] as bool,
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
      'current': current,
      'limit': limit,
      'isUnlimited': isUnlimited,
    };
  }

  bool get isAtLimit => !isUnlimited && current >= limit;
  bool get canAddMore => isUnlimited || current < limit;
  int get remaining => isUnlimited ? -1 : (limit - current);
}

