import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ModernBillingToggle extends StatelessWidget {
  final bool isMonthly;
  final ValueChanged<bool> onChanged;

  const ModernBillingToggle({
    super.key,
    required this.isMonthly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Center(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.dividerColor(brightness)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ToggleButton(
              label: 'subscription.billingToggle.monthly'.tr(),
              isLeft: true,
              isActive: isMonthly,
              onTap: () => onChanged(true),
            ),
            _ToggleButton(
              label: 'subscription.billingToggle.yearly'.tr(),
              isLeft: false,
              isActive: !isMonthly,
              onTap: () => onChanged(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isLeft;

  const _ToggleButton({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    const activeBg = AppColors.primaryColorLight;
    final inactiveFg = AppColors.primaryTextColor(brightness);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: isLeft
            ? const BorderRadius.only(
                topLeft: Radius.circular(7),
                bottomLeft: Radius.circular(7),
              )
            : const BorderRadius.only(
                topRight: Radius.circular(7),
                bottomRight: Radius.circular(7),
              ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? activeBg : AppColors.surfaceColor(brightness),
            borderRadius: isLeft
                ? const BorderRadius.only(
                    topLeft: Radius.circular(7),
                    bottomLeft: Radius.circular(7),
                  )
                : const BorderRadius.only(
                    topRight: Radius.circular(7),
                    bottomRight: Radius.circular(7),
                  ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isActive ? AppColors.neutral900 : inactiveFg,
            ),
          ),
        ),
      ),
    );
  }
}
