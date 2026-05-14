import 'package:coinalarm/features/search/data/models/trading_pair.dart';
import 'package:equatable/equatable.dart';

class Alarm extends Equatable {
  final String id;
  final String tickerId;
  final double price;
  final String triggerType;
  final String frequency;
  final bool isActive;
  final DateTime? lastTriggeredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TradingPair? ticker;

  const Alarm({
    required this.id,
    required this.tickerId,
    required this.price,
    required this.triggerType,
    required this.frequency,
    required this.isActive,
    this.ticker,
    required this.createdAt,
    required this.updatedAt,
    required this.lastTriggeredAt,
  });

  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(
      id: json['id'] as String,
      tickerId: json['tickerId'] as String,
      price: double.parse(json['price'] as String),
      triggerType: json['triggerType'] as String,
      frequency: json['frequency'] as String,
      isActive: json['isActive'] as bool,
      ticker: json['ticker'] != null
          ? TradingPair.fromJson(json['ticker'] as Map<String, dynamic>)
          : null,
      lastTriggeredAt: json['lastTriggeredAt'] != null
          ? DateTime.parse(json['lastTriggeredAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        tickerId,
        ticker,
        price,
        triggerType,
        frequency,
        isActive,
        lastTriggeredAt,
        createdAt,
        updatedAt,
      ];
}
