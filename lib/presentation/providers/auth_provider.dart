import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/user_model.dart';
import 'core_providers.dart';

/// Represents the state of an in-flight auth action (login/signup/etc).
class AuthActionState {
  final bool isLoading;
  final String? errorMessage;
  const AuthActionState({this.isLoading = false, this.errorMessage});

  AuthActionState copyWith({bool? isLoading, String? errorMessage}) => AuthActionState(
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage,
      );
}

class AuthController extends StateNotifier<AuthActionState> {
  final Ref ref;
  AuthController(this.ref) : super(const AuthActionState());

  Future<UserModel?> signInWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await ref.read(authRepositoryProvider).signInWithEmail(email, password);
      state = state.copyWith(isLoading: false);
      return user;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    }
  }

  Future<UserModel?> signUpWithEmail(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await ref.read(authRepositoryProvider).signUpWithEmail(name, email, password);
      state = state.copyWith(isLoading: false);
      return user;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      state = state.copyWith(isLoading: false);
      return user;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthActionState>(
  (ref) => AuthController(ref),
);
