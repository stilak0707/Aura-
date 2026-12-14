import '../../data/models/user_model.dart';

/// Contract for authentication. The presentation layer depends on this
/// abstraction, never on FirebaseAuth directly (Dependency Inversion).
abstract class AuthRepository {
  Stream<UserModel?> get authStateChanges;
  UserModel? get currentUser;

  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String name, String email, String password);
  Future<UserModel> signInWithGoogle();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
  Future<void> updateProfile({String? name, String? photoUrl});
}
