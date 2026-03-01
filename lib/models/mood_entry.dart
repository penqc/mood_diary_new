class MoodEntry {
  int? id;
  String mood;
  String note;
  DateTime date;
  List<String> imagePaths;

  MoodEntry({
    this.id,
    required this.mood,
    required this.note,
    required this.date,
    List<String>? imagePaths,
  }) : imagePaths = imagePaths ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'note': note,
      'date': date.toIso8601String(),
      'imagePaths': imagePaths.join(','), // 用逗号分隔存储多个路径
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      mood: map['mood'],
      note: map['note'],
      date: DateTime.parse(map['date']),
      imagePaths: map['imagePaths'] != null
          ? (map['imagePaths'] as String).split(',').where((path) => path.isNotEmpty).toList()
          : [],
    );
  }
}