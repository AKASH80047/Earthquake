import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earthquake/services/hive_service.dart';

class SettingsState {
  final bool isDarkMode;
  final String language;
  final bool notificationsEnabled;

  SettingsState({
    required this.isDarkMode,
    required this.language,
    required this.notificationsEnabled,
  });

  SettingsState copyWith({
    bool? isDarkMode,
    String? language,
    bool? notificationsEnabled,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier()
      : super(SettingsState(
          isDarkMode: HiveService.getBoolSetting('darkMode', defaultValue: true),
          language: HiveService.getStringSetting('language', defaultValue: 'English'),
          notificationsEnabled: HiveService.getBoolSetting('notifications', defaultValue: true),
        ));

  void toggleDarkMode() {
    final nextValue = !state.isDarkMode;
    HiveService.setBoolSetting('darkMode', nextValue);
    state = state.copyWith(isDarkMode: nextValue);
  }

  void setLanguage(String lang) {
    HiveService.setStringSetting('language', lang);
    state = state.copyWith(language: lang);
  }

  void toggleNotifications() {
    final nextValue = !state.notificationsEnabled;
    HiveService.setBoolSetting('notifications', nextValue);
    state = state.copyWith(notificationsEnabled: nextValue);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
