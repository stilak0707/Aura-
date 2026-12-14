enum MessageSender { user, ai }

class MessageModel {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final String? imageUrl;
  final bool isStreaming;

  const MessageModel({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.imageUrl,
    this.isStreaming = false,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      id: id,
      text: map['text'] as String? ?? '',
      sender: (map['sender'] as String? ?? 'ai') == 'user' ? MessageSender.user : MessageSender.ai,
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ?? DateTime.now(),
      imageUrl: map['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'sender': sender == MessageSender.user ? 'user' : 'ai',
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }

  MessageModel copyWith({String? text, bool? isStreaming}) {
    return MessageModel(
      id: id,
      text: text ?? this.text,
      sender: sender,
      timestamp: timestamp,
      imageUrl: imageUrl,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}

class ChatModel {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final String lastMessagePreview;

  const ChatModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.lastMessagePreview = '',
  });

  factory ChatModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatModel(
      id: id,
      title: map['title'] as String? ?? 'New Chat',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
      isPinned: map['isPinned'] as bool? ?? false,
      lastMessagePreview: map['lastMessagePreview'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'lastMessagePreview': lastMessagePreview,
    };
  }
}
