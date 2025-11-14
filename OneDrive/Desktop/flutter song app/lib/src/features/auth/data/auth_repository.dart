import 'dart:async';

import 'package:collection/collection.dart';

import 'user_profile.dart';

abstract class AuthRepository {
  Stream<UserProfile?> authStateChanges();
  UserProfile? currentUser();
  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> signOut();
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository() {
    _seedUsers();
  }

  final _controller = StreamController<UserProfile?>.broadcast();
  final _credentials = <String, _AuthCredentials>{};

  UserProfile? _currentUser;

  void _seedUsers() {
    final freeUser = UserProfile(
      id: 'user_free',
      email: 'listener@example.com',
      displayName: 'Casual Listener',
      avatarUrl: 'https://i.pravatar.cc/150?img=48',
      subscriptionTier: SubscriptionTier.free,
    );

    final premiumUser = UserProfile(
      id: 'user_premium',
      email: 'audiophile@example.com',
      displayName: 'Neon Nova',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      subscriptionTier: SubscriptionTier.premium,
      likedTrackIds: const ['track_midnight_drive', 'track_ember_skyline'],
    );

    _credentials[freeUser.email] = _AuthCredentials(
      password: 'password123',
      profile: freeUser,
    );

    _credentials[premiumUser.email] = _AuthCredentials(
      password: 'supersecure',
      profile: premiumUser,
    );
  }

  @override
  Stream<UserProfile?> authStateChanges() => _controller.stream;

  @override
  UserProfile? currentUser() => _currentUser;

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final credential = _credentials[email.toLowerCase().trim()];

    if (credential == null || credential.password != password) {
      throw AuthException('Invalid email or password');
    }

    _currentUser = credential.profile;
    _controller.add(_currentUser);
    return credential.profile;
  }

  @override
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (_credentials.containsKey(email.toLowerCase().trim())) {
      throw AuthException('Account already exists for $email');
    }

    final profile = UserProfile(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email.toLowerCase().trim(),
      displayName: displayName,
      avatarUrl: 'https://api.dicebear.com/7.x/initials/svg?seed=$displayName',
      subscriptionTier: SubscriptionTier.free,
    );

    _credentials[profile.email] = _AuthCredentials(
      password: password,
      profile: profile,
    );

    _currentUser = profile;
    _controller.add(profile);
    return profile;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}

class _AuthCredentials {
  const _AuthCredentials({
    required this.password,
    required this.profile,
  });

  final String password;
  final UserProfile profile;
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

