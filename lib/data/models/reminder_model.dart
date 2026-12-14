enum RepeatType { none, daily, weekly, monthly }

class ReminderModel {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final RepeatType repeat;
  final bool isCompleted;
  final DateTime createdAt;

  const ReminderModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.dateTime,
    this.repeat = RepeatType.none,
    this.isCompleted = false,
    required this.createdAt,
  });

  factory ReminderModel.fromMap(Map<String, dynamic> map, String id) {
    return ReminderModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dateTime: DateTime.tryParse(map['dateTime'] as String? ?? '') ?? DateTime.now(),
      repeat: RepeatType.values.firstWhere(
        (e) => e.name == (map['repeat'] as String? ?? 'none'),
        orElse: () => RepeatType.none,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'repeat': repeat.name,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ReminderModel copyWith({
    String? title,
    String? description,
    DateTime? dateTime,
    RepeatType? repeat,
    bool? isCompleted,
  }) {
    return ReminderModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      repeat: repeat ?? this.repeat,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}
