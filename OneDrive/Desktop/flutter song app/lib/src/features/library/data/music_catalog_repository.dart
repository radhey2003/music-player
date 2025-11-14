import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'models/album.dart';
import 'models/playlist.dart';
import 'models/track.dart';

class MusicCatalog {
  const MusicCatalog({
    required this.tracks,
    required this.albums,
    required this.playlists,
  });

  final List<Track> tracks;
  final List<Album> albums;
  final List<Playlist> playlists;

  Track? trackById(String id) => tracks.firstWhereOrNull((track) => track.id == id);

  Album? albumById(String id) => albums.firstWhereOrNull((album) => album.id == id);

  Playlist? playlistById(String id) => playlists.firstWhereOrNull((playlist) => playlist.id == id);
}

class MusicCatalogRepository {
  MusicCatalogRepository();

  MusicCatalog? _cache;

  Future<MusicCatalog> load() async {
    if (_cache != null) return _cache!;

    final jsonString = await rootBundle.loadString('assets/mock/music_catalog.json');
    final map = json.decode(jsonString) as Map<String, dynamic>;

    final tracks = (map['tracks'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Track.fromJson)
        .toList(growable: false);

    final albums = (map['albums'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Album.fromJson)
        .toList(growable: false);

    final playlists = (map['playlists'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Playlist.fromJson)
        .toList(growable: false);

    _cache = MusicCatalog(tracks: tracks, albums: albums, playlists: playlists);
    return _cache!;
  }
}

final musicCatalogRepositoryProvider = Provider<MusicCatalogRepository>((ref) {
  return MusicCatalogRepository();
});

final musicCatalogProvider = FutureProvider<MusicCatalog>((ref) async {
  final repository = ref.watch(musicCatalogRepositoryProvider);
  return repository.load();
});

