import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:earthquake/models/earthquake_model.dart';

class HiveService {
  static const String earthquakeBoxName = 'earthquakes_box';
  static const String settingsBoxName = 'settings_box';
  static const String cacheKey = 'cached_earthquakes';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(earthquakeBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // Cache earthquakes response
  static Future<void> cacheEarthquakes(EarthquakeModel data) async {
    final box = Hive.box(earthquakeBoxName);
    final jsonStr = jsonEncode(data.toJson());
    await box.put(cacheKey, jsonStr);
  }

  // Retrieve cached earthquakes
  static EarthquakeModel? getCachedEarthquakes() {
    final box = Hive.box(earthquakeBoxName);
    final jsonStr = box.get(cacheKey) as String?;
    if (jsonStr == null) return null;
    try {
      final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;
      return EarthquakeModel.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  // Settings: Save boolean value (e.g. Dark Mode)
  static Future<void> setBoolSetting(String key, bool value) async {
    final box = Hive.box(settingsBoxName);
    await box.put(key, value);
  }

  // Settings: Get boolean value
  static bool getBoolSetting(String key, {bool defaultValue = false}) {
    final box = Hive.box(settingsBoxName);
    return box.get(key, defaultValue: defaultValue) as bool;
  }

  // Settings: Save string value (e.g. Language)
  static Future<void> setStringSetting(String key, String value) async {
    final box = Hive.box(settingsBoxName);
    await box.put(key, value);
  }

  // Settings: Get string value
  static String getStringSetting(String key, {String defaultValue = 'English'}) {
    final box = Hive.box(settingsBoxName);
    return box.get(key, defaultValue: defaultValue) as String;
  }
}
