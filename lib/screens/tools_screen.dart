import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final List<Map<String, dynamic>> _tools = [
    {'name': 'Git Manager', 'icon': Icons.hub_outlined, 'desc': 'Manage your repositories'},
    {'name': 'Package Manager', 'icon': Icons.inventory_2_outlined, 'desc': 'NPM, PIP, Pub manager'},
    {'name': 'Network Utils', 'icon': Icons.lan_outlined, 'desc': 'Ping, Curl, SSH tools'},
    {'name': 'DB Explorer', 'icon': Icons.storage_outlined, 'desc': 'SQLite & Local DB viewer'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('Development Tools')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: _tools.length,
        itemBuilder: (ctx, i) => Container(
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_tools[i]['icon'] as IconData, size: 32, color: AppTheme.accentCyan),
              const SizedBox(height: 12),
              Text(_tools[i]['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(_tools[i]['desc'] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
