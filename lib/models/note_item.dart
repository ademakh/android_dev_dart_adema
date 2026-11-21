class NoteItem {
  final String id;
  final String title;
  final String dateText;
  bool isCompleted;

  NoteItem({
    required this.id,
    required this.title,
    required this.dateText,
    this.isCompleted = false,
  });

  // Объект -> Map (потом jsonEncode превратит это в строку)
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateText': dateText,
        'isCompleted': isCompleted,
      };

  // Map -> объект (после jsonDecode)
  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      dateText: (json['dateText'] as String?) ?? '',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }
}
