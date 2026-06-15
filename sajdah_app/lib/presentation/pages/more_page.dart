import 'package:flutter/material.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          _buildSection(
            theme,
            title: 'Prayer Settings',
            items: [
              _SettingItem(
                icon: Icons.calculate,
                title: 'Calculation Method',
                subtitle: 'Muslim World League',
                onTap: () {},
              ),
              _SettingItem(
                icon: Icons.school,
                title: 'Madhab',
                subtitle: 'Shafi\'i',
                onTap: () {},
              ),
              _SettingItem(
                icon: Icons.mosque,
                title: 'Prayer Notifications',
                subtitle: 'Adhan & reminders',
                trailing: Switch(value: true, onChanged: (_) {}),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            theme,
            title: 'Quran & Audio',
            items: [
              _SettingItem(
                icon: Icons.volume_up,
                title: 'Preferred Reciter',
                subtitle: 'Abdul Basit',
                onTap: () {},
              ),
              _SettingItem(
                icon: Icons.download,
                title: 'Download Management',
                subtitle: 'Manage offline Quran audio',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            theme,
            title: 'Silent Mode',
            items: [
              _SettingItem(
                icon: Icons.volume_off,
                title: 'Smart Silent Mode',
                subtitle: 'Auto-mute during prayer & at mosque',
                trailing: Switch(value: false, onChanged: (_) {}),
              ),
              _SettingItem(
                icon: Icons.location_on,
                title: 'My Mosque',
                subtitle: 'Set location for proximity detection',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            theme,
            title: 'General',
            items: [
              _SettingItem(
                icon: Icons.palette,
                title: 'Dark Mode',
                trailing: Switch(value: false, onChanged: (_) {}),
              ),
              _SettingItem(
                icon: Icons.info_outline,
                title: 'About Sajdah',
                subtitle: 'Version 1.0.0',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(ThemeData theme,
      {required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: theme.textTheme.labelLarge),
        ),
        Card(
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
    );
  }
}
