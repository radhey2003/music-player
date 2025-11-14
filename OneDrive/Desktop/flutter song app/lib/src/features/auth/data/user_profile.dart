enum SubscriptionTier { free, premium }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.avatarUrl,
    required this.subscriptionTier,
    this.likedTrackIds = const [],
    this.followedPlaylistIds = const [],
  });

  final String id;
  final String email;
  final String displayName;
  final String avatarUrl;
  final SubscriptionTier subscriptionTier;
  final List<String> likedTrackIds;
  final List<String> followedPlaylistIds;

  UserProfile copyWith({
    String? displayName,
    String? avatarUrl,
    SubscriptionTier? subscriptionTier,
    List<String>? likedTrackIds,
    List<String>? followedPlaylistIds,
  }) {
    return UserProfile(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      likedTrackIds: likedTrackIds ?? this.likedTrackIds,
      followedPlaylistIds: followedPlaylistIds ?? this.followedPlaylistIds,
    );
  }
}

