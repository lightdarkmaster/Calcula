import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class HapticService {
  const HapticService();

  Future<void> light({bool enabled = true}) async {
    if (!enabled || kIsWeb) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> medium({bool enabled = true}) async {
    if (!enabled || kIsWeb) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  Future<void> selection({bool enabled = true}) async {
    if (!enabled || kIsWeb) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }
}
