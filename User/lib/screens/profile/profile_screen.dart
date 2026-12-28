import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Widget menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: AppTheme.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
            ),
      trailing: trailing ??
          const Icon(
            Icons.chevron_right,
            color: AppTheme.textSecondary,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final settings = ref.watch(appSettingsProvider);
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.surfaceLight,
                  child: Icon(Icons.person, size: 35, color: AppTheme.primary),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: auth.isLoading && user == null
                      ? const LinearProgressIndicator()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Football Fan',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              user?.email ?? 'Guest Account',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                ),
                if (user != null)
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: auth.isLoading ? null : _logout,
                    icon: const Icon(
                      Icons.logout,
                      color: AppTheme.primary,
                    ),
                  ),
              ],
            ),
          ),
          if (user == null && !auth.isLoading) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/login'),
                    icon: const Icon(Icons.login),
                    label: const Text('Login'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.go('/register'),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Daftar'),
                  ),
                ),
              ],
            ),
            if (auth.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  auth.errorMessage!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 28),
          const Text(
            'PREFERENCES',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          if (settings.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                settings.errorMessage!,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                menuItem(
                  icon: Icons.favorite_outline,
                  title: 'Favorite Clubs',
                  onTap: () => context.push('/clubs?favorites=true'),
                ),
                const Divider(height: 1, indent: 65),
                menuItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () => _setNotifications(
                    !settings.notificationsEnabled,
                  ),
                  trailing: Switch(
                    value: settings.notificationsEnabled,
                    activeThumbColor: AppTheme.primary,
                    onChanged: _setNotifications,
                  ),
                ),
                const Divider(height: 1, indent: 65),
                menuItem(
                  icon: Icons.dark_mode_outlined,
                  title: 'Appearance',
                  subtitle: settings.isDarkMode ? 'Dark Mode' : 'Light Mode',
                  onTap: _toggleTheme,
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'INFORMATION',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                menuItem(
                  icon: Icons.info_outline,
                  title: 'About Liga Indonesia',
                  onTap: () => _showInfo(
                    'About Liga Indonesia',
                    'Liga Indonesia menyajikan informasi klub, pemain, '
                    'jadwal, hasil, klasemen, berita, dan fitur fantasy.',
                  ),
                ),
                const Divider(height: 1, indent: 65),
                menuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () => _showInfo(
                    'Privacy Policy',
                    'Data akun dikelola oleh server aplikasi. Sesi login '
                    'disimpan di penyimpanan aman perangkat, sedangkan tema, '
                    'preferensi notifikasi, dan klub favorit disimpan secara '
                    'lokal di perangkat.',
                  ),
                ),
                const Divider(height: 1, indent: 65),
                menuItem(
                  icon: Icons.description_outlined,
                  title: 'Terms & Conditions',
                  onTap: () => _showInfo(
                    'Terms & Conditions',
                    'Informasi pertandingan dan klasemen dapat berubah '
                    'mengikuti pembaruan sumber data. Gunakan aplikasi sesuai '
                    'ketentuan layanan dan jaga kerahasiaan akun Anda.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'LIGA INDONESIA v1.0.0',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final success = await ref.read(authProvider).logout();
    if (!success || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kamu sudah logout.')),
    );
  }

  Future<void> _setNotifications(bool value) async {
    try {
      await ref.read(appSettingsProvider).setNotificationsEnabled(value);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan preferensi: $error')),
      );
    }
  }

  Future<void> _toggleTheme() async {
    try {
      await ref.read(appSettingsProvider).toggleThemeMode();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah tema: $error')),
      );
    }
  }

  Future<void> _showInfo(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
