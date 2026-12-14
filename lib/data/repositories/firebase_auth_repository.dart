import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

/// Concrete implementation of [AuthRepository] backed by Firebase Auth
/// and Firestore (for storing extended profile fields).
class FirebaseAuthRepository implements AuthRepository {
  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  @override
  UserModel? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? 'AURA User',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  @override
  Stream<UserModel?> get authStateChanges =>
      _auth.authStateChanges().asyncMap((user) async {
        if (user == null) return null;
        final doc = await _users.doc(user.uid).get();
        if (doc.exists) return UserModel.fromMap(doc.data()!, user.uid);
        // Fallback profile if Firestore doc hasn't been created yet.
        return UserModel(
          uid: user.uid,
          name: user.displayName ?? 'AURA User',
          email: user.email ?? '',
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
        );
      });

  Future<UserModel> _ensureUserDocument(fb.User user,
      {String? nameOverride}) async {
    final docRef = _users.doc(user.uid);
    final snapshot = await docRef.get();
    if (!snapshot.exists) {
      final model = UserModel(
        uid: user.uid,
        name: nameOverride ?? user.displayName ?? 'AURA User',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        createdAt: DateTime.now(),
      );
      await docRef.set(model.toMap());
      return model;
    }
    return UserModel.fromMap(snapshot.data()!, user.uid);
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return _ensureUserDocument(cred.user!);
    } on fb.FirebaseAuthException catch (e) {
      throw AppException.auth(_mapAuthError(e));
    } catch (_) {
      throw AppException.unknown();
    }
  }

  @override
  Future<UserModel> signUpWithEmail(
      String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user?.updateDisplayName(name);
      return _ensureUserDocument(cred.user!, nameOverride: name);
    } on fb.FirebaseAuthException catch (e) {
      throw AppException.auth(_mapAuthError(e));
    } catch (_) {
      throw AppException.unknown();
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw AppException.auth('Google sign-in was cancelled.');
      }
      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCred = await _auth.signInWithCredential(credential);
      return _ensureUserDocument(userCred.user!);
    } on fb.FirebaseAuthException catch (e) {
      throw AppException.auth(_mapAuthError(e));
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException.unknown(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on fb.FirebaseAuthException catch (e) {
      throw AppException.auth(_mapAuthError(e));
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  @override
  Future<void> updateProfile({String? name, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw AppException.auth('No user is currently signed in.');
    }
    if (name != null) await user.updateDisplayName(name);
    if (photoUrl != null) await user.updatePhotoURL(photoUrl);
    await _users.doc(user.uid).update({
      'name': name,
      'photoUrl': photoUrl,
    });
  }

  String _mapAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
