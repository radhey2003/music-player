import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/data/user_profile.dart';
import '../data/music_catalog_repository.dart';
import '../../player/application/player_controller.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  static const routeName = 'library';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final catalogAsync = ref.watch(musicCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.go('/search'),
          ),
        ],
      ),
      body: catalogAsync.when(
        data: (catalog) {
          final likedTracks = catalog.tracks.where((track) => authState.user?.likedTrackIds.contains(track.id) ?? false).toList();
          final followedPlaylists = catalog.playlists.where((playlist) => authState.user?.followedPlaylistIds.contains(playlist.id) ?? false).toList();
          final isPremium = authState.user?.subscriptionTier == SubscriptionTier.premium;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (!isPremium) const _UpgradeTile(),
              const SizedBox(height: 16),
              _LibrarySection(
                title: 'Recently played',
                trailing: const Icon(Icons.history),
                child: SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: catalog.playlists.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final playlist = catalog.playlists[index];
                      return _PlaylistCard(
                        title: playlist.title,
                        subtitle: '${playlist.trackIds.length} tracks',
                        artwork: playlist.artworkUrl,
                        onTap: () => context.push('/playlist/${playlist.id}'),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _LibrarySection(
                title: 'Liked Songs',
                trailing: Text('${likedTracks.length} liked'),
                child: likedTracks.isEmpty
                    ? const _EmptyState(message: 'Nothing here yet. Discover tracks you love.')
                    : Column(
                        children: likedTracks
                            .map(
                              (track) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(track.artworkUrl, width: 56, height: 56, fit: BoxFit.cover),
                                ),
                                title: Text(track.title),
                                subtitle: Text('${track.artist} • ${track.genres.first}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.play_circle_fill),
                                  onPressed: () => ref.read(playerControllerProvider.notifier).playTrack(track.id),
                                ),
                                onTap: () => ref.read(playerControllerProvider.notifier).playTrack(track.id),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 24),
              _LibrarySection(
                title: 'Following',
                trailing: Text('${followedPlaylists.length} playlists'),
                child: followedPlaylists.isEmpty
                    ? const _EmptyState(message: 'Follow artists and playlists to see them here.')
                    : Column(
                        children: followedPlaylists
                            .map(
                              (playlist) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(playlist.artworkUrl, width: 56, height: 56, fit: BoxFit.cover),
                                ),
                                title: Text(playlist.title),
                                subtitle: Text(playlist.description),
                                onTap: () => context.push('/playlist/${playlist.id}'),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 40),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Unable to load your library\n$error')),
      ),
    );
  }
}

class _UpgradeTile extends ConsumerWidget {
  const _UpgradeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2F80ED),
            Color(0xFF1DB954),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upgrade to Premium',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Download music offline, enjoy hi-fi audio, and ad-free listening.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(authControllerProvider.notifier).upgradeToPremium(),
            style: FilledButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
            child: const Text('Unlock Premium'),
          ),
        ],
      ),
    );
  }
}

class _LibrarySection extends StatelessWidget {
  const _LibrarySection({required this.title, this.trailing, required this.child});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.title,
    required this.subtitle,
    required this.artwork,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white.withOpacity(0.05),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(artwork, height: 96, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.go('/search'),
            child: const Text('Discover music'),
          ),
        ],
      ),
    );
  }
}

