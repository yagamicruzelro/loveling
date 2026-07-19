import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Save notification preferences
  Future<void> saveSetting(String key, bool enabled) async {
    try {
      await HomeWidget.saveWidgetData<bool>(key, enabled);
      await HomeWidget.updateWidget(
        name: 'LovelingWidgetProvider',
        androidName: 'LovelingWidgetProvider',
      );
    } catch (e) {
      debugPrint("NotificationService saveSetting error: $e");
    }
  }

  /// Load notification setting
  Future<bool> getSetting(String key, {bool defaultValue = true}) async {
    try {
      final value = await HomeWidget.getWidgetData<bool>(key);
      return value ?? defaultValue;
    } catch (e) {
      debugPrint("NotificationService getSetting error: $e");
      return defaultValue;
    }
  }

  /// Sends a local notification mock action (visible in app notification logs or system)
  void showLocalNudge(String title, String body) {
    debugPrint("Local Nudge: $title - $body");
  }
}
