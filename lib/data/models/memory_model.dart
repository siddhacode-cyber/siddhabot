class MemoryModel {
  final int? id;
  final String key;
  final String value;
  final DateTime timestamp;

  MemoryModel({
    this.id,
    required this.key,
    required this.value,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MemoryModel.fromMap(Map<String, dynamic> map) {
    return MemoryModel(
      id: map['id'],
      key: map['key'],
      value: map['value'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
