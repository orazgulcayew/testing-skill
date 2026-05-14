import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:financial_chart/financial_chart.dart';
import 'package:flutter/material.dart';

extension ColorExtension on Color {
  /// Returns either black or white depending on which has better contrast
  /// against this background color.
  Color get textColor =>
      computeLuminance() < 0.5 ? AppColors.neutral50 : AppColors.neutral900;

  /// To HEX String
  String get toHexString => toARGB32().toRadixString(16);
}

extension PaintStyleExtension on PaintStyle {
  /// Extracts the background color from PaintStyle.
  ///
  /// Returns the fillColor if available, or the first color from fillGradient
  /// if it's a gradient. Returns null if neither is available.
  Color? getBackgroundColor() {
    if (fillColor != null) {
      return fillColor;
    }

    if (fillGradient != null) {
      // For gradients, use the first color as a representative color
      // This works well for most cases where gradients transition between similar colors
      // painting.Gradient is the base class, but we need to check concrete types
      if (fillGradient is LinearGradient) {
        final linearGradient = fillGradient as LinearGradient;
        if (linearGradient.colors.isNotEmpty) {
          return linearGradient.colors.first;
        }
      } else if (fillGradient is RadialGradient) {
        final radialGradient = fillGradient as RadialGradient;
        if (radialGradient.colors.isNotEmpty) {
          return radialGradient.colors.first;
        }
      } else if (fillGradient is SweepGradient) {
        final sweepGradient = fillGradient as SweepGradient;
        if (sweepGradient.colors.isNotEmpty) {
          return sweepGradient.colors.first;
        }
      }
    }

    return null;
  }
}
