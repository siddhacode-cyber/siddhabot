import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Workspaces'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () {}),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (ctx, i) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(Icons.folder, color: i % 2 == 0 ? AppTheme.accentCyan : AppTheme.accentPurple),
            title: Text('Project Workspace ${i + 1}'),
            subtitle: Text('/home/siddhamux/projects/p$i'),
            trailing: const Icon(Icons.more_vert),
            onTap: () {},
          ),
        ),
      ),
    );
  }
}
