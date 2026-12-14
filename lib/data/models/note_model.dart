class NoteModel {
  final String id;
  final String title;
  final String content;
  final String folder;
  final int colorValue;
  final bool isPinned;
  final String? voiceNoteUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.folder = 'General',
    this.colorValue = 0xFF7C4DFF,
    this.isPinned = false,
    this.voiceNoteUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map, String id) {
    return NoteModel(
      id: id,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      folder: map['folder'] as String? ?? 'General',
      colorValue: map['colorValue'] as int? ?? 0xFF7C4DFF,
      isPinned: map['isPinned'] as bool? ?? false,
      voiceNoteUrl: map['voiceNoteUrl'] as String?,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'folder': folder,
      'colorValue': colorValue,
      'isPinned': isPinned,
      'voiceNoteUrl': voiceNoteUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  NoteModel copyWith({
    String? title,
    String? content,
    String? folder,
    int? colorValue,
    bool? isPinned,
    String? voiceNoteUrl,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      folder: folder ?? this.folder,
      colorValue: colorValue ?? this.colorValue,
      isPinned: isPinned ?? this.isPinned,
      voiceNoteUrl: voiceNoteUrl ?? this.voiceNoteUrl,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
