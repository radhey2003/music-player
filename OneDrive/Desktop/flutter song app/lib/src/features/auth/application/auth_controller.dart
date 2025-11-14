import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/user_profile.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  final AuthStatus status;
  final UserProfile? user;
  final String? errorMessage;
  final bool isLoading;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthController(repository: repository);
});

class AuthController extends StateNotifier<AuthState> {
  AuthController({required this.repository}) : super(const AuthState.unknown()) {
    _listenToAuthChanges();
  }

  final AuthRepository repository;
  StreamSubscription<UserProfile?>? _sub;

  void _listenToAuthChanges() {
    _sub = repository.authStateChanges().listen((user) {
      if (user != null) {
        state = state.copyWith(status: AuthStatus.authenticated, user: user, isLoading: false, errorMessage: null);
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated, user: null, isLoading: false, errorMessage: null);
      }
    });

    final currentUser = repository.currentUser();
    if (currentUser != null) {
      state = state.copyWith(status: AuthStatus.authenticated, user: currentUser);
    } else {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.signIn(email: email, password: password);
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Something went wrong, please try again.',
      );
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to create account right now.',
      );
    }
  }

  Future<void> signOut() async {
    await repository.signOut();
  }

  Future<void> upgradeToPremium() async {
    final user = state.user;
    if (user == null) return;

    final updated = user.copyWith(subscriptionTier: SubscriptionTier.premium);
    state = state.copyWith(user: updated);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

