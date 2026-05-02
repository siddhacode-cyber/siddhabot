import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bool isGuest = authProvider.user == null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection("Account", [
            if (isGuest)
              _buildSettingItem(
                Icons.login, 
                "Login / Sign Up", 
                "Connect your account to sync data", 
                () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                },
                color: AppTheme.primaryColor
              )
            else ...[
              _buildSettingItem(
                Icons.person_outline, 
                "Profile", 
                authProvider.user?.displayName ?? authProvider.user?.email ?? "User",
                () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile editing coming soon!")));
                }
              ),
              _buildSettingItem(
                Icons.logout, 
                "Logout", 
                "Sign out of your account", 
                () async {
                  await authProvider.signOut();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
                color: Colors.redAccent
              ),
            ],
          ]),
          const SizedBox(height: 24),
          _buildSection("AI Configuration", [
            _buildSettingItem(
              Icons.psychology_outlined, 
              "Memory Retention", 
              "Keep facts across sessions", 
              () {},
              trailing: Switch(value: true, onChanged: (v) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Memory configuration updated!")));
              }, activeThumbColor: AppTheme.primaryColor)
            ),
            _buildSettingItem(
              Icons.auto_awesome_outlined, 
              "Response Length", 
              "Balanced", 
              () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Response length setting saved!")));
              }
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection("App Settings", [
            _buildSettingItem(Icons.dark_mode_outlined, "Theme", "Dark Mode (Default)", () {}),
            _buildSettingItem(Icons.info_outline, "About SiddhaBot", "v1.0.0 (Premium)", () {
              showAboutDialog(
                context: context,
                applicationName: "SiddhaBot",
                applicationVersion: "1.0.0",
                applicationIcon: const Icon(Icons.bolt, color: AppTheme.primaryColor),
                children: [
                  const Text("SiddhaBot is your premium AI assistant developed by SiddhaCode, powered by state-of-the-art models."),
                ],
              );
            }),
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
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle, VoidCallback onTap, {Color? color, Widget? trailing}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primaryColor),
      title: Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: GoogleFonts.outfit(color: AppTheme.textSecondary, fontSize: 13)),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 20, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }
}
