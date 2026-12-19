import 'dart:io';
import 'package:flutter/services.dart' show HapticFeedback as HF;

class HapticUtil {
  static Future<void> buttonTap() async {
    if (Platform.isAndroid || Platform.isIOS) {
      await HF.lightImpact();
    }
  }
}