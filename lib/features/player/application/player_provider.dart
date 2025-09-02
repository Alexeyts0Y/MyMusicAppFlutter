import 'package:demo/features/library/domain/song.dart';
import 'package:demo/shared/services/song_service.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';

class PlayerProvider extends ChangeNotifier {

    AudioPlayer _player = AudioPlayer();
    SongService _songService;
    Song? _currentSong;
    bool _isPlaying = false;
    bool isShuffleModeEnabled = false;
    bool isRepeatModeEnabled = false;

    ProcessingState _processingState = ProcessingState.idle;

    bool _isMiniPlayerVisible = false;
    bool _isFullScreenPlayerVisible = false;

    Song? get currentSong => _currentSong;
    bool get isMiniPlayerVisible => _isMiniPlayerVisible;
    bool get isFullScreenPlayerVisible => _isFullScreenPlayerVisible;
    bool get isPlaying => _isPlaying;

    //
    List<Song> _currentSongsList = [];

    List<Song>? get songs => _songService.songs;
    List<Song>? get currentSongsList => _currentSongsList;
    AudioPlayer get player => _player;
    ProcessingState get playerState => _processingState;
    bool get isReady => _processingState == ProcessingState.ready;

    Uint8List? get currentCoverArt {
        if (_currentSong == null) return null;
        if (_currentSong!.coverArt == null) return null;
        if (_currentSong!.coverArt!.isEmpty) return null;
        return _currentSong!.coverArt;
    }

    PlayerProvider(this._songService) {
        _setupListeners();
        _songService.addListener(() {
            updateSongs();
        });
    }

    Future<void> initialize() async {
        print("loading songs...");

        await loadSongs();

        print("songs loaded");
    }

    Future<void> loadSongs() async {
        try {
            print('Loaded ${_songService.songs.length} songs from repository');
            _currentSongsList = List.of(_songService.songs);
            final appDocDir = await getApplicationDocumentsDirectory();
            final audioSources = _songService.songs
                .map((song) => AudioSource.file("${appDocDir.path}/songs/${song.filePath}"))
                .toList();
            
            _player.setAudioSources(audioSources);
            
            print("finished creating audio sources");

        } catch (e, stackTrace) {
            print("Error: $e");
            print("Stack trace: $stackTrace");
        }
        notifyListeners();
    }

    Future<void> updateSongs() async {
        final appDocDir = await getApplicationDocumentsDirectory();
        final audioSources = _songService.songs
            .map((song) => AudioSource.file("${appDocDir.path}/songs/${song.filePath}"))
            .toList();
        
        if (audioSources.isNotEmpty) {
             await _player.setAudioSources(audioSources);
        }
        notifyListeners();
    }

    int _findIndexOfSong(Song target) {
        final targetId = target.id;
        for (int i = 0; i < _songService.songs.length; i++) {
            if (targetId == _songService.songs[i].id) return i;
        }
        return -1;
    }

    Future<void> playSong(Song song) async {
        _isMiniPlayerVisible = true;

        final index = _findIndexOfSong(song);

        if (index == -1) return;

        try {
            await _player.seek(Duration.zero, index: index);
            await _player.play();
        } catch (e, stackTrace) {
            print("Error playing Song $e");
            print("Stack trace: $stackTrace");
        }
        notifyListeners();
    }

    Future<void> togglePlayPause() async {
        if (isPlaying && isReady) {
            _player.pause();
        } else {
            _player.play();
        }
        notifyListeners();
    }

    Future<void> nextSong() async {
        await _player.seekToNext();
        notifyListeners();
    }

    Future<void> previousSong() async {
        await _player.seekToPrevious();
        notifyListeners();
    }

    void toggleShuffle() {
        _player.setShuffleModeEnabled(!isShuffleModeEnabled);
        notifyListeners();
    }

    void toggleRepeat() {
        isRepeatModeEnabled = !isRepeatModeEnabled;
        _player.setLoopMode(isRepeatModeEnabled ? LoopMode.one : LoopMode.off);
        notifyListeners();
    }

    void showMiniPlayer() {
        _isMiniPlayerVisible = true;
        _isFullScreenPlayerVisible = false;
        notifyListeners();
    }

    void showFullScreenPlayer() {
        _isMiniPlayerVisible = false;
        _isFullScreenPlayerVisible = true;
        notifyListeners();
    }

    void closePlayer() {
        _isMiniPlayerVisible = false;
        _isFullScreenPlayerVisible = false;
        _player.stop();
        notifyListeners();
    }

    void _setupListeners() {
        _player.currentIndexStream.listen((index) {
            if (index != null && index < _songService.songs.length) {
                _currentSong = _songService.songs[index];
                notifyListeners();
            }
        });

        _player.playbackEventStream.listen((event) {
            print('Playback event: ${event.processingState}');
            _processingState = event.processingState;
            notifyListeners();
        }, onError: (error) {
            _isPlaying = false;
            _processingState = ProcessingState.idle;
            print('Playback error: $error');
        });

        _player.playingStream.listen((isPlaying) {
            _isPlaying = isPlaying;
            notifyListeners();
        });
    }

    @override
    void dispose() {
        _player.dispose();
        super.dispose();
    }

}