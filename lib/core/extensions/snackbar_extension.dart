import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:flutter/material.dart';

extension SnackBarExtension on BuildContext {
  void showSnackBar({
    required String message,
    SnackBarType type = SnackBarType.default_,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(this);

    final snackBarStyle = switch (type) {
      SnackBarType.success => const SnackBarStyle(
          backgroundColor: AppColors.green700,
          iconPath: CoinAlarmIcons.checkCircle),
      SnackBarType.error => const SnackBarStyle(
          backgroundColor: AppColors.red500,
          iconPath: CoinAlarmIcons.errorCircle,
        ),
      SnackBarType.warning => const SnackBarStyle(
          backgroundColor: AppColors.amber600,
          iconPath: CoinAlarmIcons.errorCircle,
        ),
      SnackBarType.default_ => SnackBarStyle(
          backgroundColor: AppColors.neutralColor100(theme.brightness),
          iconPath: CoinAlarmIcons.infoCircle),
    };

    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SvgIconWidget(
              svgPath: snackBarStyle.iconPath,
              size: 24,
              color: type == SnackBarType.default_
                  ? AppColors.secondaryTextColor(theme.brightness)
                  : Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: type == SnackBarType.default_
                      ? AppColors.secondaryTextColor(theme.brightness)
                      : Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: snackBarStyle.backgroundColor,
        behavior: SnackBarBehavior.floating,
        width: isMobile ? null : 360,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: duration,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: type == SnackBarType.default_
              ? AppColors.secondaryTextColor(theme.brightness)
              : Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(this).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
}

enum SnackBarType {
  success,
  error,
  warning,
  default_,
}

class SnackBarStyle {
  final Color backgroundColor;
  final String iconPath;

  const SnackBarStyle({
    required this.backgroundColor,
    required this.iconPath,
  });
}
