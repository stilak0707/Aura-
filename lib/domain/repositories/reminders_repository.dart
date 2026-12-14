import '../../data/models/reminder_model.dart';

abstract class RemindersRepository {
  Stream<List<ReminderModel>> watchReminders(String uid);
  Future<String> createReminder(String uid, ReminderModel reminder);
  Future<void> updateReminder(String uid, ReminderModel reminder);
  Future<void> deleteReminder(String uid, String reminderId);
}
