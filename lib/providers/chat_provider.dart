import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../data/models/message_model.dart';
import '../data/local/database_helper.dart';
import '../data/models/chat_session.dart';

class ChatProvider with ChangeNotifier {
  List<MessageModel> _messages = [];
  List<ChatSession> _sessions = [];
  String? _currentChatId;
  bool _isLoading = false;
  String _selectedModel = ApiConstants.fastModel;

  List<MessageModel> get messages => _messages;
  List<ChatSession> get sessions => _sessions;
  String? get currentChatId => _currentChatId;
  bool get isLoading => _isLoading;
  bool get isSending => _isLoading;
  String get selectedModel => _selectedModel;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  void setSelectedModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  Future<void> loadSessions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('chats', orderBy: 'last_message_time DESC');
    _sessions = maps.map((m) => ChatSession.fromMap(m)).toList();
    if (_sessions.isNotEmpty && _currentChatId == null) {
      await switchChat(_sessions.first.id);
    } else if (_sessions.isEmpty) {
      await createNewChat();
    }
    notifyListeners();
  }

  Future<void> createNewChat() async {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final newSession = ChatSession(
      id: newId,
      title: "New Chat",
      lastMessageTime: DateTime.now(),
    );

    final db = await _dbHelper.database;
    await db.insert('chats', newSession.toMap());
    _sessions.insert(0, newSession);
    await switchChat(newId);
  }

  Future<void> switchChat(String chatId) async {
    _currentChatId = chatId;
    await loadMessages(chatId);
  }

  Future<void> loadMessages(String chatId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'chat_id = ?',
      whereArgs: [chatId],
      orderBy: 'timestamp ASC',
    );

    _messages = maps.map((m) => MessageModel.fromMap(m)).toList();
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    if (_currentChatId == null || content.trim().isEmpty) return;
    final String chatId = _currentChatId!;

    final userMessage = MessageModel(
      chatId: chatId,
      role: 'user',
      content: content,
      timestamp: DateTime.now(),
    );

    _messages.add(userMessage);
    notifyListeners();

    // Save user message to DB
    final db = await _dbHelper.database;
    await db.insert('messages', userMessage.toMap());

    // Update chat title if it's the first message
    if (_messages.length == 1) {
      final title = content.length > 30 ? "${content.substring(0, 27)}..." : content;
      await db.update('chats', {'title': title}, where: 'id = ?', whereArgs: [chatId]);
      await loadSessions();
    }

    _isLoading = true;
    notifyListeners();

    try {
      // Fetch memories for context
      final memories = await _dbHelper.database.then((db) => db.query('memory'));
      String memoryContext = "";
      if (memories.isNotEmpty) {
        memoryContext = "\nHere are some things you know about the user:\n${memories.map((m) => "- ${m['key']}: ${m['value']}").join("\n")}";
      }

      final systemPrompt = {
        "role": "system",
        "content": "You are SiddhaBot, a premium AI assistant developed by SiddhaCode. "
                   "You are helpful, professional, and friendly. "
                   "Always identify yourself as being developed by SiddhaCode if asked."
                   "$memoryContext"
      };

      final apiMessages = [
        systemPrompt,
        ..._messages.map((m) => {"role": m.role, "content": m.content}),
      ];

      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/chat/completions"),
        headers: {
          "Authorization": "Bearer ${ApiConstants.openRouterKey}",
          "Content-Type": "application/json",
          "HTTP-Referer": "https://siddhabot.app",
          "X-Title": "SiddhaBot",
        },
        body: jsonEncode({
          "model": _selectedModel,
          "messages": apiMessages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final botContent = data['choices'][0]['message']['content'];

        final botMessage = MessageModel(
          chatId: chatId,
          role: 'assistant',
          content: botContent,
          timestamp: DateTime.now(),
        );

        _messages.add(botMessage);
        await db.insert('messages', botMessage.toMap());
        
        // Update last message time in session
        await db.update('chats', {'last_message_time': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [chatId]);
        await loadSessions();
      } else {
        print("API Error: ${response.statusCode} - ${response.body}");
        final errorMessage = MessageModel(
          chatId: chatId,
          role: 'assistant',
          content: "Sorry, I'm having trouble connecting to the ${_selectedModel.split('/').last} model right now. Error: ${response.statusCode}",
          timestamp: DateTime.now(),
        );
        _messages.add(errorMessage);
        notifyListeners();
      }
    } catch (e) {
      print("Exception: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearChat() async {
    if (_currentChatId == null) return;
    final db = await _dbHelper.database;
    await db.delete('messages', where: 'chat_id = ?', whereArgs: [_currentChatId]);
    _messages.clear();
    notifyListeners();
  }

  Future<void> deleteChat(String chatId) async {
    final db = await _dbHelper.database;
    await db.delete('chats', where: 'id = ?', whereArgs: [chatId]);
    await db.delete('messages', where: 'chat_id = ?', whereArgs: [chatId]);
    await loadSessions();
    if (_currentChatId == chatId) {
      _currentChatId = null;
      if (_sessions.isNotEmpty) {
        await switchChat(_sessions.first.id);
      } else {
        await createNewChat();
      }
    }
  }
}
