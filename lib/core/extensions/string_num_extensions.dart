import 'dart:math' as math;

import 'package:flutter/material.dart';

extension DoubleExtension on double {
  /// Round half down (0.5 always rounds toward floor).
  int roundHalfDown() {
    int floorValue = floor();
    double decimal = this - floorValue;

    if (decimal > 0.5) {
      return floorValue + 1;
    } else {
      return floorValue;
    }
  }
}

extension NumExtension on num {
  int inferPrecision() {
    if (this == 0) return 0;
    final log10 = math.log(abs()) / math.log(10);
    return -log10.round();
  }
}

extension StringExtension on String {
  double getTextWidth({
    required TextStyle style,
  }) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: this, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.size.width;
  }
}
