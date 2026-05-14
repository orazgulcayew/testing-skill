import 'package:flutter/foundation.dart';

class WindowCloseHandler {
  static VoidCallback? _onClose;

  static void register(VoidCallback? callback) {
    _onClose = callback;
  }

  static void unregister() {
    _onClose = null;
  }

  static VoidCallback? get onClose => _onClose;
}
