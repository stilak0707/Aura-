import 'package:flutter_test/flutter_test.dart';
import 'package:aura/data/models/note_model.dart';
import 'package:aura/data/models/reminder_model.dart';
import 'package:aura/data/models/chat_model.dart';

void main() {
  group('NoteModel', () {
    test('serializes to and from a map without losing data', () {
      final note = NoteModel(
        id: '1',
        title: 'Groceries',
        content: 'Milk, eggs, bread',
        folder: 'Personal',
        colorValue: 0xFF7C4DFF,
        isPinned: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 2),
      );
      final map = note.toMap();
      final restored = NoteModel.fromMap(map, note.id);

      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.isPinned, true);
    });
  });

  group('ReminderModel', () {
    test('defaults to RepeatType.none when repeat is missing', () {
      final map = {
        'title': 'Standup',
        'dateTime': DateTime(2026, 2, 1).toIso8601String(),
        'createdAt': DateTime(2026, 1, 1).toIso8601String(),
      };
      final reminder = ReminderModel.fromMap(map, 'r1');
      expect(reminder.repeat, RepeatType.none);
    });
  });

  group('MessageModel', () {
    test('round-trips sender correctly', () {
      final message = MessageModel(
        id: 'm1',
        text: 'Hello AURA',
        sender: MessageSender.user,
        timestamp: DateTime.now(),
      );
      final restored = MessageModel.fromMap(message.toMap(), message.id);
      expect(restored.sender, MessageSender.user);
      expect(restored.text, 'Hello AURA');
    });
  });
}
