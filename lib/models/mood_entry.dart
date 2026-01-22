class MoodEntry {
  int? id;
  String mood;
  String note;
  DateTime date;
  String? imagePath;

  MoodEntry({
    this.id,
    required this.mood,
    required this.note,
    required this.date,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'note': note,
      'date': date.toIso8601String(),
      'imagePath': imagePath,
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      mood: map['mood'],
      note: map['note'],
      date: DateTime.parse(map['date']),
      imagePath: map['imagePath'],
    );
  }
}