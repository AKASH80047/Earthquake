import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/settings_provider.dart';
import 'package:earthquake/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final authState = ref.watch(authProvider);

    final isDark = settings.isDarkMode;
    final cardColor = isDark ? const Color(0xFF1E252D) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0F1216), const Color(0xFF1A1F26)]
                : [const Color(0xFFEDF1F6), const Color(0xFFF5F7FA)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // 1. User Info Header Card
              _buildUserInfoCard(authState, cardColor, textColor, subTextColor),
              const SizedBox(height: 24),

              // 2. Settings Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Application Settings',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              _buildSettingsList(settings, settingsNotifier, cardColor, textColor, subTextColor),
              const SizedBox(height: 24),

              // 3. Support & Resources Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Support & About',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              _buildAboutList(context, cardColor, textColor, subTextColor),
              const SizedBox(height: 32),

              // 4. Logout Button
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go('/auth');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withOpacity(0.12),
                  foregroundColor: Colors.red,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.red, width: 1),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Log Out Account',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoCard(
      AuthState authState, Color cardColor, Color textColor, Color subTextColor) {
    final userName = authState.user?.name ?? 'Akash Pandey';
    final userEmail = authState.user?.email ?? 'akp991892@gmail.com';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.15),
            backgroundImage: const NetworkImage('https://api.dicebear.com/7.x/adventurer/png?seed=Akash'),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userEmail,
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Verified User',
                        style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(SettingsState settings, SettingsNotifier notifier,
      Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // Dark mode switch
          SwitchListTile(
            title: Text('Dark Theme', style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Text('Enable premium dark theme mode', style: TextStyle(color: subTextColor, fontSize: 11)),
            value: settings.isDarkMode,
            activeColor: AppTheme.primaryColor,
            onChanged: (val) {
              notifier.toggleDarkMode();
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // Notifications switch
          SwitchListTile(
            title: Text('Push Notifications', style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Text('Receive alerts on high magnitude events', style: TextStyle(color: subTextColor, fontSize: 11)),
            value: settings.notificationsEnabled,
            activeColor: AppTheme.primaryColor,
            onChanged: (val) {
              notifier.toggleNotifications();
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // Language selector
          ListTile(
            title: Text('App Language', style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
            subtitle: Text('Change app localize dictionary', style: TextStyle(color: subTextColor, fontSize: 11)),
            trailing: DropdownButton<String>(
              value: settings.language,
              dropdownColor: cardColor,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
              underline: const SizedBox(),
              items: ['English', 'Spanish', 'Hindi', 'Japanese'].map((String lang) {
                return DropdownMenuItem<String>(
                  value: lang,
                  child: Text(lang),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  notifier.setLanguage(val);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutList(BuildContext context, Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppTheme.secondaryColor),
            title: Text('Emergency Help Center', style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
            trailing: Icon(Icons.arrow_forward_ios, size: 14, color: textColor.withOpacity(0.3)),
            onTap: () {
              // Redirect to SOS Tab
              context.go('/home?tab=3');
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.secondaryColor),
            title: Text('App Version', style: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w600)),
            trailing: const Text('1.0.0 (Build 1)', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
