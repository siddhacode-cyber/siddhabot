import 'package:flutter/material.dart';
import '../data/local/database_helper.dart';
import '../data/models/memory_model.dart';

class MemoryProvider with ChangeNotifier {
  List<MemoryModel> _memories = [];
  bool _isLoading = false;

  List<MemoryModel> get memories => _memories;
  bool get isLoading => _isLoading;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> loadMemories() async {
    _isLoading = true;
    notifyListeners();

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('memory', orderBy: 'timestamp DESC');
    _memories = maps.map((m) => MemoryModel.fromMap(m)).toList();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addMemory(String key, String value) async {
    final memory = MemoryModel(
      key: key,
      value: value,
      timestamp: DateTime.now(),
    );

    final db = await _dbHelper.database;
    await db.insert('memory', memory.toMap());
    await loadMemories();
  }

  Future<void> deleteMemory(int id) async {
    final db = await _dbHelper.database;
    await db.delete('memory', where: 'id = ?', whereArgs: [id]);
    await loadMemories();
  }
}
