class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    required this.description,
    required this.owner,
    required this.artworkUrl,
    required this.trackIds,
    required this.tags,
    this.isPublic = true,
    this.followers = 0,
    this.isCurated = false,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      owner: json['owner'] as String,
      artworkUrl: json['artworkUrl'] as String,
      trackIds: (json['trackIds'] as List<dynamic>).cast<String>(),
      tags: (json['tags'] as List<dynamic>).cast<String>(),
      isPublic: json['isPublic'] as bool? ?? true,
      followers: json['followers'] as int? ?? 0,
      isCurated: json['isCurated'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String description;
  final String owner;
  final String artworkUrl;
  final List<String> trackIds;
  final List<String> tags;
  final bool isPublic;
  final int followers;
  final bool isCurated;
}

