import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> with SingleTickerProviderStateMixin {
  int _activeTab = 0;
  bool _showSidebar = true;
  String _currentLang = 'python';

  final List<_CodeFile> _openFiles = [
    _CodeFile(name: 'main.py', lang: 'python', content: '# Welcome to SiddhaMux\nprint("Hello World")'),
    _CodeFile(name: 'index.html', lang: 'html', content: '<h1>SiddhaMux Web</h1>'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Row(
        children: [
          if (_showSidebar) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildToolbar(),
                _buildFileTabs(),
                Expanded(child: _buildEditor()),
                _buildStatusBar(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        mini: true,
        backgroundColor: AppTheme.accentCyan,
        onPressed: () => setState(() => _showSidebar = !_showSidebar),
        child: Icon(_showSidebar ? Icons.menu_open : Icons.menu, color: Colors.white),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      color: AppTheme.bgSecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('FILES', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _openFiles.length,
              itemBuilder: (ctx, i) {
                final file = _openFiles[i];
                final isActive = i == _activeTab;
                return ListTile(
                  dense: true,
                  leading: Icon(_fileIcon(file.lang), size: 18, color: isActive ? AppTheme.accentCyan : AppTheme.textMuted),
                  title: Text(file.name, style: TextStyle(color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary, fontSize: 13)),
                  selected: isActive,
                  onTap: () => setState(() {
                    _activeTab = i;
                    _currentLang = file.lang;
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      height: 48,
      color: AppTheme.bgSecondary,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          const Text(' SiddhaMux Editor', style: TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(icon: const Icon(Icons.play_arrow, color: AppTheme.accentGreen), onPressed: _runCode),
          IconButton(icon: const Icon(Icons.public, color: AppTheme.accentCyan), onPressed: _openWebPreview),
          IconButton(icon: const Icon(Icons.save, color: AppTheme.textSecondary), onPressed: () {}),
        ],
      ),
    );
  }

  Widget _buildFileTabs() {
    return Container(
      height: 35,
      color: AppTheme.bgCard,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _openFiles.length,
        itemBuilder: (ctx, i) {
          final file = _openFiles[i];
          final isActive = i == _activeTab;
          return GestureDetector(
            onTap: () => setState(() {
              _activeTab = i;
              _currentLang = file.lang;
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive ? AppTheme.bgPrimary : Colors.transparent,
                border: Border(right: BorderSide(color: AppTheme.borderColor)),
              ),
              child: Text(file.name, style: TextStyle(color: isActive ? AppTheme.accentCyan : AppTheme.textSecondary, fontSize: 12)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditor() {
    final file = _openFiles[_activeTab];
    return TextField(
      controller: TextEditingController(text: file.content),
      maxLines: null,
      expands: true,
      style: GoogleFonts.firaCode(fontSize: 14, color: AppTheme.textPrimary),
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.all(16),
        border: InputBorder.none,
        fillColor: AppTheme.bgPrimary,
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      height: 24,
      color: AppTheme.bgSecondary,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Text(_currentLang.toUpperCase(), style: const TextStyle(color: AppTheme.accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
          const Spacer(),
          const Text('UTF-8', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
        ],
      ),
    );
  }

  void _runCode() {
    // Show output in bottom sheet
  }

  void _openWebPreview() {
    // Show web view
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        color: AppTheme.bgPrimary,
        child: Column(
          children: [
            AppBar(title: const Text('Web Preview'), backgroundColor: AppTheme.bgSecondary, leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))),
            const Expanded(child: Center(child: Text('Web Browser View Placeholder'))),
          ],
        ),
      ),
    );
  }

  IconData _fileIcon(String lang) {
    switch (lang) {
      case 'python': return Icons.code;
      case 'html': return Icons.html;
      default: return Icons.insert_drive_file;
    }
  }
}

class _CodeFile {
  String name, lang, content;
  bool isDirty;
  _CodeFile({required this.name, required this.lang, required this.content, this.isDirty = false});
}
