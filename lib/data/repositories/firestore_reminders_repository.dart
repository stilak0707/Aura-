import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/repositories/reminders_repository.dart';
import '../models/reminder_model.dart';

class FirestoreRemindersRepository implements RemindersRepository {
  final FirebaseFirestore _firestore;
  FirestoreRemindersRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _reminders(String uid) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .collection(AppConstants.remindersCollection);

  @override
  Stream<List<ReminderModel>> watchReminders(String uid) {
    return _reminders(uid).orderBy('dateTime').snapshots().map(
          (snap) => snap.docs.map((d) => ReminderModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  @override
  Future<String> createReminder(String uid, ReminderModel reminder) async {
    final ref = await _reminders(uid).add(reminder.toMap());
    return ref.id;
  }

  @override
  Future<void> updateReminder(String uid, ReminderModel reminder) async {
    await _reminders(uid).doc(reminder.id).update(reminder.toMap());
  }

  @override
  Future<void> deleteReminder(String uid, String reminderId) async {
    await _reminders(uid).doc(reminderId).delete();
  }
}
