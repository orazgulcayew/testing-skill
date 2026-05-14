import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PlanBadge extends StatelessWidget {
  final String planName;
  final bool isFree;
  final bool compact;

  const PlanBadge({
    super.key,
    required this.planName,
    this.isFree = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.neutralColor300(brightness)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (!isFree)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.selectedItemColor(brightness),
              ),
            ),
          Text(
            planName,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.primaryTextColor(brightness),
            ),
          ),
        ],
      ),
    );
  }
}
