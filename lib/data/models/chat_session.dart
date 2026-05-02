class ChatSession {
  final String id;
  final String title;
  final DateTime lastMessageTime;

  ChatSession({
    required this.id,
    required this.title,
    required this.lastMessageTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'last_message_time': lastMessageTime.toIso8601String(),
    };
  }

  factory ChatSession.fromMap(Map<String, dynamic> map) {
    return ChatSession(
      id: map['id'],
      title: map['title'],
      lastMessageTime: DateTime.parse(map['last_message_time']),
    );
  }
}
