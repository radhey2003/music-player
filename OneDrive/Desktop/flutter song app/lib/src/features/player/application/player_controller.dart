import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:collection/collection.dart';

import '../../library/data/models/track.dart';
import '../../library/data/music_catalog_repository.dart';

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final playerControllerProvider = StateNotifierProvider<PlayerController, PlayerViewState>((ref) {
  final audioPlayer = ref.watch(audioPlayerProvider);
  final catalogRepository = ref.watch(musicCatalogRepositoryProvider);
  return PlayerController(
    audioPlayer: audioPlayer,
    catalogRepository: catalogRepository,
  );
});

final nowPlayingTrackProvider = Provider<Track?>((ref) {
  return ref.watch(playerControllerProvider).currentTrack;
});

class PlayerViewState {
  const PlayerViewState({
    required this.queue,
    this.currentTrack,
    this.position = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.isBuffering = false,
    this.loopMode = LoopMode.off,
    this.shuffleModeEnabled = false,
  });

  PlayerViewState copyWith({
    List<Track>? queue,
    Track? Function()? currentTrack,
    Duration? position,
    Duration? bufferedPosition,
    Duration? duration,
    bool? isPlaying,
    bool? isBuffering,
    LoopMode? loopMode,
    bool? shuffleModeEnabled,
  }) {
    return PlayerViewState(
      queue: queue ?? this.queue,
      currentTrack: currentTrack != null ? currentTrack() : this.currentTrack,
      position: position ?? this.position,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      loopMode: loopMode ?? this.loopMode,
      shuffleModeEnabled: shuffleModeEnabled ?? this.shuffleModeEnabled,
    );
  }

  final List<Track> queue;
  final Track? currentTrack;
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;
  final bool isPlaying;
  final bool isBuffering;
  final LoopMode loopMode;
  final bool shuffleModeEnabled;
}

class PlayerController extends StateNotifier<PlayerViewState> {
  PlayerController({
    required AudioPlayer audioPlayer,
    required this.catalogRepository,
  })  : _audioPlayer = audioPlayer,
        super(const PlayerViewState(queue: [])) {
    _init();
  }

  final AudioPlayer _audioPlayer;
  final MusicCatalogRepository catalogRepository;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _bufferedPositionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<ProcessingState>? _processingStateSub;

  Future<void> _init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _listenStreams();
  }

  void _listenStreams() {
    _positionSub = _audioPlayer.positionStream.listen((position) {
      state = state.copyWith(position: position);
    });

    _durationSub = _audioPlayer.durationStream.listen((duration) {
      state = state.copyWith(duration: duration ?? Duration.zero);
    });

    _bufferedPositionSub = _audioPlayer.bufferedPositionStream.listen((buffered) {
      state = state.copyWith(bufferedPosition: buffered);
    });

    _playerStateSub = _audioPlayer.playerStateStream.listen((playerState) {
      state = state.copyWith(
        isPlaying: playerState.playing,
        loopMode: _audioPlayer.loopMode,
        shuffleModeEnabled: _audioPlayer.shuffleModeEnabled,
      );
    });

    _processingStateSub = _audioPlayer.processingStateStream.listen((processingState) {
      final buffering = processingState == ProcessingState.buffering || processingState == ProcessingState.loading;
      state = state.copyWith(isBuffering: buffering);
      if (processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });
  }

  Future<void> playTrack(String trackId, {List<String>? queueTrackIds}) async {
    final catalog = await catalogRepository.load();
    final track = catalog.trackById(trackId);
    if (track == null) return;

    final queue = queueTrackIds != null
        ? queueTrackIds.map((id) => catalog.trackById(id)).whereNotNull().toList(growable: false)
        : [track];

    state = state.copyWith(queue: queue, currentTrack: () => track, duration: Duration.zero, position: Duration.zero);

    try {
      await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(track.audioUrl)));
      await _audioPlayer.play();
    } catch (_) {
      state = state.copyWith(isBuffering: false);
    }
  }

  Future<void> togglePlayPause() async {
    if (state.currentTrack == null) return;
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> playNext() async {
    if (state.queue.isEmpty || state.currentTrack == null) return;
    final currentIndex = state.queue.indexWhere((track) => track.id == state.currentTrack!.id);
    final nextIndex = (currentIndex + 1) % state.queue.length;
    final nextTrack = state.queue[nextIndex];
    await playTrack(nextTrack.id, queueTrackIds: state.queue.map((track) => track.id).toList());
  }

  Future<void> playPrevious() async {
    if (state.queue.isEmpty || state.currentTrack == null) return;
    final currentIndex = state.queue.indexWhere((track) => track.id == state.currentTrack!.id);
    final previousIndex = (currentIndex - 1) < 0 ? state.queue.length - 1 : currentIndex - 1;
    final previousTrack = state.queue[previousIndex];
    await playTrack(previousTrack.id, queueTrackIds: state.queue.map((track) => track.id).toList());
  }

  void shuffleQueue() {
    final queue = [...state.queue]..shuffle();
    state = state.copyWith(queue: queue);
    unawaited(_audioPlayer.setShuffleModeEnabled(true));
  }

  Future<void> setLoopMode(LoopMode mode) async {
    await _audioPlayer.setLoopMode(mode);
    state = state.copyWith(loopMode: mode);
  }

  void _handleTrackCompleted() {
    if (state.loopMode == LoopMode.one) {
      _audioPlayer.seek(Duration.zero);
      _audioPlayer.play();
      return;
    }
    playNext();
  }

  Future<void> seedRecommendations() async {
    final catalog = await catalogRepository.load();
    final curated = catalog.playlists.firstWhereOrNull((playlist) => playlist.isCurated) ?? catalog.playlists.first;
    if (curated == null) return;
    final queue = curated.trackIds.map((id) => catalog.trackById(id)).whereNotNull().toList();
    state = state.copyWith(queue: queue);
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _bufferedPositionSub?.cancel();
    _playerStateSub?.cancel();
    _processingStateSub?.cancel();
    super.dispose();
  }
}

