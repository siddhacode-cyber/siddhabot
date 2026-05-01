import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<String> _lines = [
    'SiddhaMux Terminal [Version 1.0.0]',
    'Copyright (c) 2026 SiddhaCode. All rights reserved.',
    '',
    'Type "help" for a list of available commands.',
    '',
  ];

  void _executeCommand(String cmd) {
    if (cmd.trim().isEmpty) return;
    setState(() {
      _lines.add('siddha@mux:~\$ $cmd');
      if (cmd == 'clear') {
        _lines.clear();
      } else if (cmd == 'help') {
        _lines.addAll([
          'Available commands:',
          '  help     Show this list',
          '  ls       List files',
          '  clear    Clear the terminal',
          '  python   Start python environment',
          '  node     Start node environment',
        ]);
      } else {
        _lines.add('Command not found: $cmd');
      }
      _lines.add('');
    });
    _inputCtrl.clear();
    _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent + 50, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Terminal'),
        backgroundColor: AppTheme.bgSecondary,
        actions: [
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => _lines.clear())),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(12),
              itemCount: _lines.length,
              itemBuilder: (ctx, i) => Text(
                _lines[i],
                style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 13),
              ),
            ),
          ),
          Container(
            color: AppTheme.bgSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Text('~\$ ', style: TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold)),
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 14),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'Command...'),
                    onSubmitted: _executeCommand,
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: AppTheme.accentCyan), onPressed: () => _executeCommand(_inputCtrl.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
