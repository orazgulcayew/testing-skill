import 'package:flutter/foundation.dart';

void printError(String message, {String? tag}) {
  if (kDebugMode) {
    // Red
    print('\x1B[31m[ERROR] ${tag != null ? '[$tag]' : ''} $message \x1B[0m');
  }
}

void printWarning(String message, {String? tag}) {
  if (kDebugMode) {
    // Yellow
    print('\x1B[33m[WARNING] ${tag != null ? '[$tag]' : ''} $message \x1B[0m');
  }
}

void printSuccess(String message, {String? tag}) {
  if (kDebugMode) {
    // Green
    print('\x1B[32m[SUCCESS] ${tag != null ? '[$tag]' : ''} $message \x1B[0m');
  }
}

void printInfo(String message, {String? tag}) {
  if (kDebugMode) {
    // Blue
    print('\x1B[34m[INFO] ${tag != null ? '[$tag]' : ''} $message \x1B[0m');
  }
}
