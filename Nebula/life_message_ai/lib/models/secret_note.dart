class SecretNote {
  final int id;
  final String text;
  final String timestamp;

  SecretNote({
    required this.id,
    required this.text,
    required this.timestamp,
  });

  factory SecretNote.fromJson(Map<String, dynamic> json) {
    return SecretNote(
      id: json['id'] ?? 0,
      text: json['text'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }
}