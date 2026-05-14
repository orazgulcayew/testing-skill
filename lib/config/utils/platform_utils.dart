import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

bool isMobilePlatform() {
  if (kIsWeb) return false;

  return Platform.isAndroid || Platform.isIOS;
}

bool isDesktopPlatform() {
  if (kIsWeb) return false;

  return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}

bool isLandscape(BuildContext context) {
  return MediaQuery.of(context).orientation == Orientation.landscape;
}
