import 'package:flutter/services.dart';

/// Helpers for copying text to the system clipboard.
abstract final class ClipboardHelper {
  static Future<void> copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
