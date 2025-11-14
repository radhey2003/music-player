class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.artworkUrl,
    required this.trackIds,
    required this.releaseDate,
    this.themeColor,
    this.description,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      artworkUrl: json['artworkUrl'] as String,
      trackIds: (json['trackIds'] as List<dynamic>).cast<String>(),
      releaseDate: DateTime.parse(json['releaseDate'] as String),
      themeColor: json['themeColor'] as String?,
      description: json['description'] as String?,
    );
  }

  final String id;
  final String title;
  final String artist;
  final String artworkUrl;
  final List<String> trackIds;
  final DateTime releaseDate;
  final String? themeColor;
  final String? description;
}

