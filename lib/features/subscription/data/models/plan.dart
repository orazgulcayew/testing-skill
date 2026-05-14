import 'plan_limit.dart';

class Plan {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final double priceMonthly;
  final double priceYearly;
  final List<String>? features;
  final List<PlanLimit> limits;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Plan({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
    required this.priceMonthly,
    required this.priceYearly,
    this.features,
    required this.limits,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool,
      priceMonthly: _parsePrice(json['priceMonthly']),
      priceYearly: _parsePrice(json['priceYearly']),
      features: json['features'] != null
          ? (json['features'] as List<dynamic>)
              .map((e) => e.toString())
              .toList()
          : null,
      limits: (json['limits'] as List<dynamic>?)
              ?.map((e) => PlanLimit.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static double _parsePrice(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.parse(value);
    } else {
      return 0.0;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'isActive': isActive,
      'priceMonthly': priceMonthly,
      'priceYearly': priceYearly,
      'features': features,
      'limits': limits.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  PlanLimit? getLimitByType(LimitType type) {
    try {
      return limits.firstWhere((limit) => limit.limitType == type);
    } catch (_) {
      return null;
    }
  }
}
