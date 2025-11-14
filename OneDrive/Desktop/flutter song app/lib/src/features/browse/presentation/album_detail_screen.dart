import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../library/data/music_catalog_repository.dart';
import '../../library/data/models/album.dart';
import '../../library/data/models/track.dart';
import '../../player/application/player_controller.dart';

class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({required this.albumId, super.key});

  static const routeName = 'album';
  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(musicCatalogProvider);

    return Scaffold(
      body: catalogAsync.when(
        data: (catalog) {
          final album = catalog.albumById(albumId);
          if (album == null) {
            return const Center(child: Text('Album not found'));
          }
          final tracks = album.trackIds.map((id) => catalog.trackById(id)).whereType<Track>().toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 360,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(album.title),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(album.artworkUrl, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.4),
                              Colors.black.withOpacity(0.9),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(album.artist, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        '${album.releaseDate.year} • ${tracks.length} tracks',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                      if (album.description != null) ...[
                        const SizedBox(height: 12),
                        Text(album.description!, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: tracks.isEmpty
                            ? null
                            : () => ref.read(playerControllerProvider.notifier).playTrack(
                                  tracks.first.id,
                                  queueTrackIds: tracks.map((e) => e.id).toList(),
                                ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Play album'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                  final track = tracks[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        track.artworkUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(track.title),
                    subtitle: Text('Track ${index + 1} • ${_formatDuration(track.duration)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_circle_outline),
                      onPressed: () => ref.read(playerControllerProvider.notifier).playTrack(
                            track.id,
                            queueTrackIds: tracks.map((e) => e.id).toList(),
                          ),
                    ),
                    onTap: () => ref.read(playerControllerProvider.notifier).playTrack(
                          track.id,
                          queueTrackIds: tracks.map((e) => e.id).toList(),
                        ),
                  );
                  },
                  childCount: tracks.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to open album\n$error')),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

