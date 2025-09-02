import 'dart:io';

import 'package:demo/data/repositories/song_repository.dart';
import 'package:demo/features/library/domain/song.dart';
import 'package:flutter/material.dart';

class SongService extends ChangeNotifier{

    final SongRepository _repository;
    List<Song> _songs = [];

    SongService(this._repository) {
        loadSongs();
    }

    Future<void> loadSongs() async {
        _songs = await _repository.getSongs();
        notifyListeners();
    }

    List<Song> get songs => _songs;

    Future<void> addSong(File file) async {
        await _repository.addSong(file);
        await loadSongs();
    }

    Future<void> deleteSong(String id) async {
        await _repository.deleteSong(id);
        await loadSongs();
    }
}