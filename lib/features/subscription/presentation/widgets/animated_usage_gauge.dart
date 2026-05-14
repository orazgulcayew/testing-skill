import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class AnimatedUsageGauge extends StatefulWidget {
  final String label;
  final int current;
  final int limit;
  final bool isUnlimited;
  final String icon;
  final Color? color;
  final bool compact;

  const AnimatedUsageGauge({
    super.key,
    required this.label,
    required this.current,
    required this.limit,
    this.isUnlimited = false,
    required this.icon,
    this.color,
    this.compact = false,
  });

  @override
  State<AnimatedUsageGauge> createState() => _AnimatedUsageGaugeState();
}

class _AnimatedUsageGaugeState extends State<AnimatedUsageGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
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
  void didUpdateWidget(AnimatedUsageGauge oldWidget) {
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

  Color get gaugeColor {
    if (widget.color != null) return widget.color!;
    final brightness = Theme.of(context).brightness;
    final progress = widget.isUnlimited
        ? 1.0
        : widget.limit > 0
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

    // Compact mode sizing
    final containerPadding = widget.compact ? 12.0 : 20.0;
    final iconPadding = widget.compact ? 8.0 : 12.0;
    final iconSize = widget.compact ? 20.0 : 24.0;
    final horizontalGap = widget.compact ? 12.0 : 16.0;
    final verticalGap = widget.compact ? 8.0 : 12.0;
    final circularSize = widget.compact ? 48.0 : 60.0;
    final progressHeight = widget.compact ? 6.0 : 8.0;
    final borderRadius = widget.compact ? 12.0 : 16.0;
    final iconBorderRadius = widget.compact ? 8.0 : 12.0;
    final fontSize = widget.compact ? 11.0 : 12.0;

    return Container(
      padding: EdgeInsets.all(containerPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor(brightness),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.dividerColor(brightness),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(iconPadding),
            decoration: BoxDecoration(
              color: AppColors.neutralColor200(brightness),
              borderRadius: BorderRadius.circular(iconBorderRadius),
            ),
            child: SvgIconWidget(
              svgPath: widget.icon,
              color: gaugeColor,
              size: iconSize,
            ),
          ),
          Gap(horizontalGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        widget.label,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: widget.compact ? 13 : null,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      widget.isUnlimited
                          ? 'subscription.planCard.unlimited'.tr()
                          : '${widget.current} / ${widget.limit}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isAtLimit ? Colors.red : gaugeColor,
                            fontSize: widget.compact ? 13 : null,
                          ),
                    ),
                  ],
                ),
                Gap(verticalGap),
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progressAnimation.value,
                        minHeight: progressHeight,
                        backgroundColor: AppColors.neutralColor200(brightness),
                        valueColor: AlwaysStoppedAnimation<Color>(gaugeColor),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Gap(horizontalGap),
          SizedBox(
            width: circularSize,
            height: circularSize,
            child: AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: circularSize,
                      height: circularSize,
                      child: CircularProgressIndicator(
                        value: _progressAnimation.value,
                        strokeWidth: widget.compact ? 5 : 6,
                        backgroundColor: AppColors.neutralColor200(brightness),
                        valueColor: AlwaysStoppedAnimation<Color>(gaugeColor),
                      ),
                    ),
                    Text(
                      widget.isUnlimited
                          ? '∞'
                          : '${(_progressAnimation.value * 100).toInt()}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: gaugeColor,
                            fontSize: fontSize,
                          ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
