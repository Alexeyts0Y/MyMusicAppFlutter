import 'package:demo/features/library/domain/song.dart';
import 'package:hive/hive.dart';

class SongDatasource {
    
    final Box<Song> _songsBox;

    SongDatasource(this._songsBox);

    Future<List<Song>> getAll() async {
        return _songsBox.values.toList();
    }

    Future<void> addSong(Song song) async {
        await _songsBox.put(song.id, song);
    }

    Future<void> deleteSong(String id) async {
        await _songsBox.delete(id);
    }
}