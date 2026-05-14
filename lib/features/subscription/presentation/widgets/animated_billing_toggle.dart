import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class AnimatedBillingToggle extends StatefulWidget {
  final bool isMonthly;
  final ValueChanged<bool> onChanged;
  final String monthlyLabel;
  final String yearlyLabel;
  final String? yearlySavingsText;

  const AnimatedBillingToggle({
    super.key,
    required this.isMonthly,
    required this.onChanged,
    this.monthlyLabel = 'Monthly',
    this.yearlyLabel = 'Yearly',
    this.yearlySavingsText,
  });

  @override
  State<AnimatedBillingToggle> createState() => _AnimatedBillingToggleState();
}

class _AnimatedBillingToggleState extends State<AnimatedBillingToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));

    // Initialize color animation in build method instead
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (!widget.isMonthly) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AnimatedBillingToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isMonthly != widget.isMonthly) {
      // Update color animation with current theme
      final brightness = Theme.of(context).brightness;
      final primaryColor = AppColors.primaryColor(brightness);
      _colorAnimation = ColorTween(
        begin: primaryColor.withOpacity(0.15),
        end: primaryColor,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));

      if (widget.isMonthly) {
        _controller.reverse();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update color animation when theme changes with better gradient colors
    final brightness = Theme.of(context).brightness;
    final primaryColor = AppColors.primaryColor(brightness);
    // Use more vibrant colors for the animation
    _colorAnimation = ColorTween(
      begin: primaryColor.withOpacity(0.15),
      end: primaryColor,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primaryColor = AppColors.primaryColor(brightness);
    final isDark = brightness == Brightness.dark;

    // Use a more vibrant background with subtle gradient
    final backgroundColor =
        isDark ? AppColors.neutral800.withOpacity(0.8) : Colors.white;
    final borderColor =
        isDark ? AppColors.neutral700.withOpacity(0.6) : AppColors.neutral200;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.4)
                    : Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
                spreadRadius: 0,
              ),
              if (!isDark)
                BoxShadow(
                  color: primaryColor.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return Positioned.fill(
                    child: Align(
                      alignment: Alignment(
                        _slideAnimation.value * 2 - 1,
                        0,
                      ),
                      child: FractionallySizedBox(
                        widthFactor: 0.5,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _colorAnimation.value ?? primaryColor,
                                _colorAnimation.value?.withOpacity(0.9) ??
                                    primaryColor.withOpacity(0.9),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                                spreadRadius: 0,
                              ),
                              BoxShadow(
                                color: primaryColor.withOpacity(0.2),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildToggleButton(
                    context,
                    widget.monthlyLabel.isEmpty ? 'subscription.billingToggle.monthly'.tr() : widget.monthlyLabel,
                    widget.isMonthly,
                    () => widget.onChanged(true),
                  ),
                  _buildToggleButton(
                    context,
                    widget.yearlyLabel.isEmpty ? 'subscription.billingToggle.yearly'.tr() : widget.yearlyLabel,
                    !widget.isMonthly,
                    () => widget.onChanged(false),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (widget.yearlySavingsText != null && !widget.isMonthly) ...[
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.amber100.withOpacity(0.3),
                  AppColors.amber200.withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.amber400.withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.amber400.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 12,
                  color: AppColors.amber600,
                ),
                const Gap(4),
                Text(
                  widget.yearlySavingsText!,
                  style: TextStyle(
                    color: AppColors.amber600,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildToggleButton(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final brightness = Theme.of(context).brightness;
    final primaryColor = AppColors.primaryColor(brightness);
    final isDark = brightness == Brightness.dark;

    // Better text colors with more contrast
    final textColor = isSelected
        ? Colors.white
        : (isDark ? AppColors.neutral300 : AppColors.neutral600);

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.8,
              shadows: isSelected
                  ? [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
