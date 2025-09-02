import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class BackgroundAudioPlayerHandler extends BaseAudioHandler with QueueHandler {

    final _player = AudioPlayer();

    ProcessingState _processingState = ProcessingState.idle;
    bool isPlaying = false;
    bool isShuffleModeEnabled = false;
    bool isRepeatModeEnabled = false;

    AudioPlayer get player => _player;
    bool get isBuffering => _processingState == ProcessingState.buffering;
    bool get isReady => _processingState == ProcessingState.ready;

    BackgroundAudioPlayerHandler() {
        _player.playbackEventStream
            .map(_transformEvent)
            .pipe(playbackState);
    }
  
    Future<void> setAudioSources(List<AudioSource> audioSources) async {
        await _player.setAudioSources(audioSources);
    }

    Future<void> playSong(int index) async {
        await _player.seek(Duration.zero, index: index);
        await _player.play();
    }

    Future<void> togglePlayPause() async {
        if (isPlaying && isReady) {
            _player.pause();
        } else {
            _player.play();
        }
    }

    @override
    Future<void> play() => _player.play();

    @override
    Future<void> pause() => _player.pause();

    @override
    Future<void> stop() => _player.stop();

    @override
    Future<void> skipToNext() => _player.seekToNext();

    @override
    Future<void> skipToPrevious() => _player.seekToPrevious();

    @override
    Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) {
        LoopMode? mode;
        switch (repeatMode) {
            case AudioServiceRepeatMode.none:
                mode = LoopMode.off;
            case AudioServiceRepeatMode.one:
                mode = LoopMode.one;
            case AudioServiceRepeatMode.group:
            case AudioServiceRepeatMode.all:
                mode = LoopMode.all;
        }
        return _player.setLoopMode(mode);
    }

    Future<void> toggleShuffleMode() async {
        isShuffleModeEnabled = !isShuffleModeEnabled;
        await _player.setShuffleModeEnabled(isShuffleModeEnabled);
    }

    Future<void> toggleRepeatMode() async {
        isRepeatModeEnabled = !isRepeatModeEnabled;
        await _player.setLoopMode(isRepeatModeEnabled ? LoopMode.one : LoopMode.all);
    }

    Future<void> stopMusic() async {
        await _player.stop();
    }

    void dispose() {
        _player.dispose();
    }

    @override
    Future<void> seek(Duration position) => _player.seek(position);

    PlaybackState _transformEvent(PlaybackEvent event) {
        return PlaybackState(
        controls: [
            if (_player.playing) MediaControl.pause else MediaControl.play,
            MediaControl.skipToPrevious,
            MediaControl.skipToNext,
        ],
        systemActions: {
            MediaAction.play,
            MediaAction.pause,
            MediaAction.skipToPrevious,
            MediaAction.skipToNext,
            MediaAction.seek,
        },
        processingState: {
            ProcessingState.idle: AudioProcessingState.idle,
            ProcessingState.loading: AudioProcessingState.loading,
            ProcessingState.buffering: AudioProcessingState.buffering,
            ProcessingState.ready: AudioProcessingState.ready,
            ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
        playing: _player.playing,
        updatePosition: _player.position,
        );
    }
}