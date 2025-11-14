import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../application/player_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerControllerProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final track = playerState.currentTrack;

    if (track == null) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.white.withOpacity(0.06),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(24),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => const _FullPlayerSheet(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  track.artworkUrl,
                  height: 48,
                  width: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(playerState.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill),
                iconSize: 40,
                color: Theme.of(context).colorScheme.primary,
                onPressed: controller.togglePlayPause,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next_rounded),
                onPressed: controller.playNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullPlayerSheet extends ConsumerWidget {
  const _FullPlayerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerControllerProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final track = playerState.currentTrack;
    if (track == null) return const SizedBox();

    final progress = playerState.duration.inMilliseconds == 0
        ? 0.0
        : playerState.position.inMilliseconds / playerState.duration.inMilliseconds;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF242234),
            Color(0xFF191922),
          ],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(track.artworkUrl, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(track.title, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(track.artist, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Slider(
            value: progress.isNaN ? 0 : progress.clamp(0, 1),
            onChanged: (value) {
              final position = Duration(
                milliseconds: (playerState.duration.inMilliseconds * value).round(),
              );
              controller.seek(position);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(playerState.position)),
                Text(_formatDuration(playerState.duration)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shuffle),
                onPressed: controller.shuffleQueue,
              ),
              IconButton(
                iconSize: 36,
                icon: const Icon(Icons.skip_previous_rounded),
                onPressed: controller.playPrevious,
              ),
              InkResponse(
                radius: 36,
                onTap: controller.togglePlayPause,
                child: Icon(
                  playerState.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              IconButton(
                iconSize: 36,
                icon: const Icon(Icons.skip_next_rounded),
                onPressed: controller.playNext,
              ),
              IconButton(
                icon: Icon(
                  playerState.loopMode == LoopMode.one
                      ? Icons.repeat_one_on
                      : playerState.loopMode == LoopMode.all
                          ? Icons.repeat_on
                          : Icons.repeat,
                ),
                onPressed: () {
                  final nextMode = switch (playerState.loopMode) {
                    LoopMode.off => LoopMode.all,
                    LoopMode.all => LoopMode.one,
                    LoopMode.one => LoopMode.off,
                  };
                  controller.setLoopMode(nextMode);
                },
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

