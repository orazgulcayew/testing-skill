import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:flutter/material.dart';

extension SizeExtension on BuildContext {
  bool get isMobile => MediaQuery.sizeOf(this).width < kTabletBreakpoint;
  bool get isTablet =>
      MediaQuery.sizeOf(this).width >= kTabletBreakpoint &&
      MediaQuery.sizeOf(this).width < kDesktopBreakpoint;
  bool get isDesktop => MediaQuery.sizeOf(this).width >= kDesktopBreakpoint;
}
