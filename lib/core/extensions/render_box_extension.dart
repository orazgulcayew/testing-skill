import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

extension RenderBoxExtension on RenderBox {
  Offset getAdjustedGlobalPosition({Offset offset = Offset.zero}) {
    final globalPosition = localToGlobal(offset);
    final titleBarHeight = _getTitleBarHeight();
    return Offset(globalPosition.dx, globalPosition.dy - titleBarHeight);
  }

  double _getTitleBarHeight() {
    if (kIsWeb) return 0.0;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return 36.0;
    }
    return 0.0;
  }
}

extension OffsetExtension on Offset {
  Offset adjustForTitleBar() {
    double titleBarHeight = 0.0;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      titleBarHeight = 36.0;
    }
    return Offset(dx, dy - titleBarHeight);
  }
}
