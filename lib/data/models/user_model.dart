class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final int totalChats;
  final int notesCount;
  final int reminderCount;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    this.totalChats = 0,
    this.notesCount = 0,
    this.reminderCount = 0,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] as String? ?? 'AURA User',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      totalChats: map['totalChats'] as int? ?? 0,
      notesCount: map['notesCount'] as int? ?? 0,
      reminderCount: map['reminderCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'totalChats': totalChats,
      'notesCount': notesCount,
      'reminderCount': reminderCount,
    };
  }

  UserModel copyWith({String? name, String? photoUrl}) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      totalChats: totalChats,
      notesCount: notesCount,
      reminderCount: reminderCount,
    );
  }
}
