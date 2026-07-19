import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

/// DatabaseService handles all direct persistence of data
/// and simplifies cloud/real-time mock synchronization.
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  /// Save string key-value pair to widget data (SharedPreferences backend)
  Future<bool> saveString(String key, String value) async {
    try {
      final success = await HomeWidget.saveWidgetData<String>(key, value);
      return success ?? false;
    } catch (e) {
      debugPrint("DatabaseService error saving $key: $e");
      return false;
    }
  }

  /// Get string value for key
  Future<String?> getString(String key) async {
    try {
      return await HomeWidget.getWidgetData<String>(key);
    } catch (e) {
      debugPrint("DatabaseService error reading $key: $e");
      return null;
    }
  }

  /// Save int key-value pair
  Future<bool> saveInt(String key, int value) async {
    try {
      final success = await HomeWidget.saveWidgetData<int>(key, value);
      return success ?? false;
    } catch (e) {
      debugPrint("DatabaseService error saving $key: $e");
      return false;
    }
  }

  /// Get int value for key
  Future<int?> getInt(String key) async {
    try {
      return await HomeWidget.getWidgetData<int>(key);
    } catch (e) {
      debugPrint("DatabaseService error reading $key: $e");
      return null;
    }
  }

  /// Save bool key-value pair
  Future<bool> saveBool(String key, bool value) async {
    try {
      final success = await HomeWidget.saveWidgetData<bool>(key, value);
      return success ?? false;
    } catch (e) {
      debugPrint("DatabaseService error saving $key: $e");
      return false;
    }
  }

  /// Get bool value for key
  Future<bool?> getBool(String key) async {
    try {
      return await HomeWidget.getWidgetData<bool>(key);
    } catch (e) {
      debugPrint("DatabaseService error reading $key: $e");
      return null;
    }
  }

  /// Triggers a widget layout reload
  Future<void> updateWidget() async {
    try {
      await HomeWidget.updateWidget(
        name: 'LovelingWidgetProvider',
        androidName: 'LovelingWidgetProvider',
      );
    } catch (e) {
      debugPrint("DatabaseService widget update failed: $e");
    }
  }
}
