import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/subscription/data/models/plan_limit.dart';
import 'package:coinalarm/features/subscription/data/models/user_limits.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class UsageStatsCard extends StatelessWidget {
  final UserLimits limits;
  final bool compact;

  const UsageStatsCard({
    super.key,
    required this.limits,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor(brightness),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.neutralColor200(brightness),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryColor(brightness).withOpacity(0.3),
                  ),
                ),
                child: SvgIconWidget(
                  svgPath: CoinAlarmIcons.chartRealtime,
                  color: AppColors.iconColor(brightness),
                  size: 24,
                ),
              ),
              const Gap(12),
              Expanded(
                child: Text(
                  'subscription.usageStats.title'.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          Gap(compact ? 16 : 20),
          ...LimitType.values.map((type) {
            final limitInfo = limits.getLimit(type);
            if (limitInfo == null) return const SizedBox.shrink();

            return Padding(
              padding: EdgeInsets.only(bottom: compact ? 12 : 16),
              child: _UsageItem(
                icon: _getLimitIcon(type),
                label: _getLimitLabel(type),
                current: limitInfo.current,
                limit: limitInfo.limit,
                isUnlimited: limitInfo.isUnlimited,
                compact: compact,
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getLimitIcon(LimitType type) {
    switch (type) {
      case LimitType.alarms:
        return CoinAlarmIcons.bell;
      case LimitType.watchlists:
        return CoinAlarmIcons.watchlistsFeature;
      case LimitType.tickersPerWatchlist:
        return CoinAlarmIcons.chartRealtime;
      case LimitType.drawings:
        return CoinAlarmIcons.chartDrawings;
      case LimitType.indicators:
        return DrawingIcons.indicators;
    }
  }

  String _getLimitLabel(LimitType type) {
    switch (type) {
      case LimitType.alarms:
        return 'subscription.limitTypes.alarms'.tr();
      case LimitType.watchlists:
        return 'subscription.limitTypes.watchlists'.tr();
      case LimitType.tickersPerWatchlist:
        return 'subscription.limitTypes.tickersPerWatchlist'.tr();
      case LimitType.drawings:
        return 'subscription.limitTypes.drawings'.tr();
      case LimitType.indicators:
        return 'subscription.limitTypes.indicators'.tr();
    }
  }
}

class _UsageItem extends StatefulWidget {
  final String icon;
  final String label;
  final int current;
  final int limit;
  final bool isUnlimited;
  final bool compact;

  const _UsageItem({
    required this.icon,
    required this.label,
    required this.current,
    required this.limit,
    required this.isUnlimited,
    this.compact = false,
  });

  @override
  State<_UsageItem> createState() => _UsageItemState();
}

class _UsageItemState extends State<_UsageItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    final progress = widget.isUnlimited
        ? 1.0
        : widget.limit > 0
            ? (widget.current / widget.limit).clamp(0.0, 1.0)
            : 0.0;

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(_UsageItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current ||
        oldWidget.limit != widget.limit ||
        oldWidget.isUnlimited != widget.isUnlimited) {
      final progress = widget.isUnlimited
          ? 1.0
          : widget.limit > 0
              ? (widget.current / widget.limit).clamp(0.0, 1.0)
              : 0.0;

      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));

      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _progressColor {
    final brightness = Theme.of(context).brightness;
    if (widget.isUnlimited) return AppColors.blue500;

    final progress = widget.limit > 0
        ? (widget.current / widget.limit).clamp(0.0, 1.0)
        : 0.0;

    if (progress >= 0.9) return Colors.red;
    if (progress >= 0.7) return Colors.orange;
    return AppColors.onSecondaryBackgroundIconColor(brightness);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isAtLimit = !widget.isUnlimited && widget.current >= widget.limit;

    return Container(
      padding: EdgeInsets.all(widget.compact ? 12 : 14),
      decoration: BoxDecoration(
        color: AppColors.neutralColor100(brightness),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(widget.compact ? 6 : 8),
                decoration: BoxDecoration(
                  color: _progressColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgIconWidget(
                  svgPath: widget.icon,
                  color: _progressColor,
                  size: widget.compact ? 16 : 18,
                ),
              ),
              Gap(widget.compact ? 10 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: widget.compact ? 13 : null,
                          ),
                    ),
                    const Gap(4),
                    Text(
                      widget.isUnlimited
                          ? 'subscription.usageStats.unlimitedUsage'.tr()
                          : 'subscription.usageStats.usageCount'.tr(namedArgs: {'current': widget.current.toString(), 'limit': widget.limit.toString()}),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryTextColor(brightness),
                            fontSize: widget.compact ? 11 : 12,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                widget.isUnlimited
                    ? '∞'
                    : '${((widget.current / (widget.limit > 0 ? widget.limit : 1)) * 100).toInt()}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isAtLimit ? Colors.red : _progressColor,
                      fontSize: widget.compact ? 14 : null,
                    ),
              ),
            ],
          ),
          Gap(widget.compact ? 8 : 10),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _progressAnimation.value,
                  minHeight: widget.compact ? 5 : 6,
                  backgroundColor: AppColors.neutralColor200(brightness),
                  valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
                ),
              );
            },
          ),
          if (isAtLimit) ...[
            const Gap(8),
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: AppColors.secondaryColorText(brightness),
                ),
                const Gap(6),
                Expanded(
                  child: Text(
                    'subscription.usageStats.limitReached'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryColorText(brightness),
                        ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
