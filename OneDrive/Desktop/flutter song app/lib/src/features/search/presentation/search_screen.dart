import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../library/data/music_catalog_repository.dart';
import '../../library/data/models/track.dart';
import '../../player/application/player_controller.dart';

class SearchScreen extends HookConsumerWidget {
  const SearchScreen({super.key});

  static const routeName = 'search';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queryController = useTextEditingController();
    final query = useState('');
    final catalogAsync = ref.watch(musicCatalogProvider);

    useEffect(() {
      void listener() {
        query.value = queryController.text;
      }

      queryController.addListener(listener);
      return () => queryController.removeListener(listener);
    }, [queryController]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: catalogAsync.when(
        data: (catalog) {
          final filteredTracks = catalog.tracks.where((track) {
            final term = query.value.toLowerCase();
            if (term.isEmpty) return true;
            return track.title.toLowerCase().contains(term) ||
                track.artist.toLowerCase().contains(term) ||
                track.genres.any((genre) => genre.toLowerCase().contains(term));
          }).toList();

          final genres = {
            for (final track in catalog.tracks) ...track.genres,
          }.toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: queryController,
                decoration: InputDecoration(
                  hintText: 'Songs, artists, moods...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: genres.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final genre = genres[index];
                    final isSelected = query.value.toLowerCase() == genre.toLowerCase();
                    return ChoiceChip(
                      label: Text(genre),
                      selected: isSelected,
                      onSelected: (_) {
                        if (isSelected) {
                          query.value = '';
                          queryController.clear();
                        } else {
                          query.value = genre;
                          queryController.text = genre;
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              if (filteredTracks.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: Text('Nothing found. Try another mood.')),
                )
              else
                ...filteredTracks.map(
                  (track) => _SearchTrackTile(
                    track: track,
                    onPlay: () => ref.read(playerControllerProvider.notifier).playTrack(
                          track.id,
                          queueTrackIds: filteredTracks.map((e) => e.id).toList(),
                        ),
                  ),
                ),
              const SizedBox(height: 24),
              const _CuratedCollections(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Search is offline right now\n$error')),
      ),
    );
  }
}

class _SearchTrackTile extends StatelessWidget {
  const _SearchTrackTile({required this.track, required this.onPlay});

  final Track track;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(track.artworkUrl, width: 54, height: 54, fit: BoxFit.cover),
      ),
      title: Text(track.title),
      subtitle: Text(
        '${track.artist} • ${track.genres.join(', ')}',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.play_circle_fill),
        onPressed: onPlay,
      ),
      onTap: onPlay,
    );
  }
}

class _CuratedCollections extends ConsumerWidget {
  const _CuratedCollections();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(musicCatalogProvider);

    return catalogAsync.when(
      data: (catalog) {
        final collections = catalog.playlists.take(6).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Text(
              'Curated Collections',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: collections.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final playlist = collections[index];
                return GestureDetector(
                  onTap: () => context.push('/playlist/${playlist.id}'),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white.withOpacity(0.05),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            playlist.artworkUrl,
                            height: 90,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          playlist.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          playlist.tags.join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

