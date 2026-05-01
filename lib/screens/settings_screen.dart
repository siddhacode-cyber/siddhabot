import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection('Appearance', [
            _buildTile(Icons.palette_outlined, 'Theme Mode', 'Dark'),
            _buildTile(Icons.font_download_outlined, 'Editor Font', 'Fira Code'),
          ]),
          _buildSection('Environment', [
            _buildTile(Icons.terminal_outlined, 'Default Shell', 'bash'),
            _buildTile(Icons.folder_copy_outlined, 'Working Directory', '/home/siddhamux'),
          ]),
          _buildSection('About', [
            _buildTile(Icons.info_outline, 'Version', '1.0.0'),
            _buildTile(Icons.update, 'Check for Updates', 'Up to date'),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(title, style: TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        ...children,
        const Divider(color: AppTheme.borderColor),
      ],
    );
  }

  Widget _buildTile(IconData icon, String title, String trailing) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textSecondary, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: Text(trailing, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      onTap: () {},
    );
  }
}
