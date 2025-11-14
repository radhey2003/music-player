import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../../library/data/music_catalog_repository.dart';
import '../../library/data/models/playlist.dart';
import '../../library/data/models/track.dart';
import '../../player/application/player_controller.dart';

class PlaylistScreen extends ConsumerWidget {
  const PlaylistScreen({required this.playlistId, super.key});

  static const routeName = 'playlist';
  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(musicCatalogProvider);

    return Scaffold(
      body: catalogAsync.when(
        data: (catalog) {
          final playlist = catalog.playlistById(playlistId);
          if (playlist == null) {
            return const Center(child: Text('Playlist not found'));
          }
          final tracks = playlist.trackIds
              .map((id) => catalog.trackById(id))
              .whereType<Track>()
              .toList(growable: false);
          final isPremium = ref.watch(authControllerProvider).user?.subscriptionTier == SubscriptionTier.premium;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                floating: true,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(playlist.title),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(playlist.artworkUrl, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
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
                      Text(
                        playlist.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.white12,
                            child: const Icon(Icons.music_note),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${playlist.owner} • ${playlist.followers} followers',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          FilledButton.icon(
                            onPressed: tracks.isEmpty
                                ? null
                                : () => ref.read(playerControllerProvider.notifier).playTrack(
                                      tracks.first.id,
                                      queueTrackIds: tracks.map((track) => track.id).toList(),
                                    ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Play'),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: isPremium ? () {} : null,
                            icon: const Icon(Icons.download_outlined),
                            label: Text(isPremium ? 'Download' : 'Premium only'),
                          ),
                        ],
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
                    leading: Text(
                      '${index + 1}'.padLeft(2, '0'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white60),
                    ),
                    title: Text(track.title),
                    subtitle: Text('${track.artist} • ${_formatDuration(track.duration)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_horiz),
                      onPressed: () {},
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
        error: (error, _) => Center(child: Text('Unable to open playlist\n$error')),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

