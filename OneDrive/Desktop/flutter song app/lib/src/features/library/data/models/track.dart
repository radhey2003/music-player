class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.albumId,
    required this.duration,
    required this.audioUrl,
    required this.artworkUrl,
    required this.genres,
    this.isExplicit = false,
    this.playCount = 0,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      albumId: json['albumId'] as String,
      duration: Duration(seconds: json['duration'] as int),
      audioUrl: json['audioUrl'] as String,
      artworkUrl: json['artworkUrl'] as String,
      genres: (json['genres'] as List<dynamic>).cast<String>(),
      isExplicit: json['isExplicit'] as bool? ?? false,
      playCount: json['playCount'] as int? ?? 0,
    );
  }

  final String id;
  final String title;
  final String artist;
  final String albumId;
  final Duration duration;
  final String audioUrl;
  final String artworkUrl;
  final List<String> genres;
  final bool isExplicit;
  final int playCount;
}

