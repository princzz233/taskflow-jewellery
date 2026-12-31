import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _pushNotificationsEnabled = true;
  bool _emailNotificationsEnabled = false;
  bool _darkModeEnabled = false;
  bool _biometricEnabled = false;
  bool _autoSyncEnabled = true;
  String _language = 'English';
  String _themeMode = 'System';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _pushNotificationsEnabled = prefs.getBool('push_notifications_enabled') ?? true;
      _emailNotificationsEnabled = prefs.getBool('email_notifications_enabled') ?? false;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
      _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
      _autoSyncEnabled = prefs.getBool('auto_sync_enabled') ?? true;
      _language = prefs.getString('language') ?? 'English';
      _themeMode = prefs.getString('theme_mode') ?? 'System';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        children: [
          // Notifications Section
          _buildSectionHeader('Notifications'),
          const SizedBox(height: AppConstants.spacingMD),
          _buildSwitchTile(
            'Enable Notifications',
            'Receive all notifications',
            _notificationsEnabled,
            (value) {
              setState(() => _notificationsEnabled = value);
              _saveSetting('notifications_enabled', value);
            },
            icon: Icons.notifications_outlined,
          ),
          _buildSwitchTile(
            'Push Notifications',
            'Receive push notifications on device',
            _pushNotificationsEnabled,
            (value) {
              setState(() => _pushNotificationsEnabled = value);
              _saveSetting('push_notifications_enabled', value);
            },
            icon: Icons.phone_android,
            enabled: _notificationsEnabled,
          ),
          _buildSwitchTile(
            'Email Notifications',
            'Receive email notifications for important updates',
            _emailNotificationsEnabled,
            (value) {
              setState(() => _emailNotificationsEnabled = value);
              _saveSetting('email_notifications_enabled', value);
            },
            icon: Icons.email_outlined,
            enabled: _notificationsEnabled,
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Appearance Section
          _buildSectionHeader('Appearance'),
          const SizedBox(height: AppConstants.spacingMD),
          _buildSwitchTile(
            'Dark Mode',
            'Use dark theme',
            _darkModeEnabled,
            (value) {
              setState(() => _darkModeEnabled = value);
              _saveSetting('dark_mode_enabled', value);
              // TODO: Apply theme change
            },
            icon: Icons.dark_mode_outlined,
          ),
          _buildDropdownTile(
            'Theme Mode',
            'Choose theme preference',
            _themeMode,
            ['Light', 'Dark', 'System'],
            (value) {
              setState(() => _themeMode = value!);
              _saveSetting('theme_mode', value);
            },
            icon: Icons.palette_outlined,
          ),
          _buildDropdownTile(
            'Language',
            'Select app language',
            _language,
            ['English', 'Hindi', 'Gujarati', 'Marathi'],
            (value) {
              setState(() => _language = value!);
              _saveSetting('language', value);
            },
            icon: Icons.language_outlined,
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Security Section
          _buildSectionHeader('Security'),
          const SizedBox(height: AppConstants.spacingMD),
          _buildSwitchTile(
            'Biometric Lock',
            'Use fingerprint/face ID to unlock app',
            _biometricEnabled,
            (value) {
              setState(() => _biometricEnabled = value);
              _saveSetting('biometric_enabled', value);
            },
            icon: Icons.fingerprint_outlined,
          ),
          _buildActionTile(
            'Change Password',
            'Update your account password',
            Icons.lock_outlined,
            () {
              // TODO: Navigate to change password
            },
          ),
          _buildActionTile(
            'Privacy Policy',
            'View our privacy policy',
            Icons.privacy_tip_outlined,
            () {
              // TODO: Show privacy policy
            },
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Sync Section
          _buildSectionHeader('Data & Sync'),
          const SizedBox(height: AppConstants.spacingMD),
          _buildSwitchTile(
            'Auto Sync',
            'Automatically sync data in background',
            _autoSyncEnabled,
            (value) {
              setState(() => _autoSyncEnabled = value);
              _saveSetting('auto_sync_enabled', value);
            },
            icon: Icons.sync_outlined,
          ),
          _buildActionTile(
            'Sync Now',
            'Manually sync data with server',
            Icons.cloud_upload_outlined,
            () async {
              // TODO: Trigger sync
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sync completed'), backgroundColor: AppConstants.successColor),
              );
            },
          ),
          _buildActionTile(
            'Clear Cache',
            'Clear local cached data',
            Icons.clear_all_outlined,
            () => _showClearCacheDialog(),
          ),
          _buildActionTile(
            'Export Data',
            'Export your tasks and data',
            Icons.download_outlined,
            () {
              // TODO: Export data
            },
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Account Section
          _buildSectionHeader('Account'),
          const SizedBox(height: AppConstants.spacingMD),
          _buildActionTile(
            'Edit Profile',
            'Update your personal information',
            Icons.person_outlined,
            () => context.push('/profile'),
          ),
          if (currentUser?.role == UserRole.manager || currentUser?.role == UserRole.admin) ...[
            _buildActionTile(
              'Manage Staff',
              'Add, edit or remove team members',
              Icons.people_outlined,
              () => context.push('/staff'),
            ),
          ],
          _buildActionTile(
            'Help & Support',
            'Get help or contact support',
            Icons.help_outlined,
            () {
              // TODO: Show help
            },
          ),
          _buildActionTile(
            'About',
            'App version and information',
            Icons.info_outlined,
            () => _showAboutDialog(),
          ),
          const SizedBox(height: AppConstants.spacingLG),

          // Logout
          _buildLogoutButton(),
          const SizedBox(height: AppConstants.spacingXXL),

          // Version Info
          Center(
            child: Text(
              '${AppConstants.appName} v${AppConstants.version} (${AppConstants.buildNumber})',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppConstants.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXS),
          Center(
            child: Text(
              'Made by ${AppConstants.developerName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppConstants.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: AppConstants.textPrimary,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged, {
    IconData? icon,
    bool enabled = true,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
      child: SwitchListTile(
        title: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
        secondary: icon != null
            ? Icon(icon, color: enabled ? AppConstants.primaryColor : AppConstants.textSecondary)
            : null,
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: AppConstants.primaryColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMD),
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged, {
    IconData? icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
      child: ListTile(
        title: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
        leading: icon != null ? Icon(icon, color: AppConstants.primaryColor) : null,
        trailing: DropdownButton<String>(
          value: value,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
          underline: const SizedBox(),
          icon: Icon(Icons.keyboard_arrow_down, color: AppConstants.textSecondary),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMD),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
      child: ListTile(
        title: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppConstants.textSecondary)),
        leading: Icon(icon, color: AppConstants.primaryColor),
        trailing: Icon(Icons.chevron_right, color: AppConstants.textSecondary),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMD),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout, color: AppConstants.errorColor),
        label: Text(
          'Logout',
          style: TextStyle(color: AppConstants.errorColor, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppConstants.errorColor, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMD),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusMD)),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          PrimaryButton(text: 'Logout', onPressed: () => Navigator.pop(context, true), backgroundColor: AppConstants.errorColor),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(currentUserProvider.notifier).clearCurrentUser();
      if (mounted) context.go('/login');
    }
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear all locally cached data. You may need to re-sync.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              // TODO: Clear cache
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared'), backgroundColor: AppConstants.successColor),
              );
            },
            child: const Text('Clear', style: TextStyle(color: AppConstants.errorColor)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.version,
      applicationIcon: const Icon(Icons.diamond, size: 48, color: AppConstants.primaryColor),
      children: [
        const SizedBox(height: AppConstants.spacingMD),
        Text(
          'Professional Task Management for Jewellery Industry',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.spacingMD),
        Text(
          'Made by ${AppConstants.developerName}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}